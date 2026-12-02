"""Bugs conocidos: cada test afirma el comportamiento DESEADO y esta marcado
``xfail(strict=True)``. Cuando se arregle el bug el test pasara (XPASS) y, al ser
estricto, fallara la suite: es la senal para quitar el marcador (y revisar los
snapshots de contrato afectados).

SEC-n  : hallazgos de seguridad pedidos explicitamente.
BUG-n  : hallazgos adicionales descubiertos al caracterizar (ver informe).

Los tests SIN marcador de este archivo son guardas de comportamiento que ya es
correcto hoy y debe conservarse tras los fixes.
"""

import pytest

from geoanemia_back.information.models import Event
from geoanemia_back.information.models import Information
from geoanemia_back.survey.models import FormImportTask
from geoanemia_back.survey.models import FormResponse
from geoanemia_back.survey.tests.factories import FormImportTaskFactory
from geoanemia_back.survey.tests.factories import QuestionFactory
from geoanemia_back.survey.tests.factories import make_anemia_response
from geoanemia_back.survey.tests.factories import valid_answers
from geoanemia_back.survey.tests.helpers import xlsx_rows
from geoanemia_back.users.models import User
from geoanemia_back.users.tests.factories import AdminFactory
from geoanemia_back.users.tests.factories import NurseFactory

pytestmark = pytest.mark.django_db

FR = "/api/survey/form-response/"
IMP = "/api/survey/imports/"


# Bugs ya corregidos: sus tests dejan de ser xfail y quedan como tests de regresión.
FIXED_SEC: set[int] = {1, 3, 4, 5, 6, 7}  # SEC-2 descartado: es intencional
FIXED_BUG: set[int] = {1, 4}

_REGRESSION = pytest.mark.usefixtures()  # marcador neutro


def sec(n: int, text: str):
    if n in FIXED_SEC:
        return _REGRESSION
    return pytest.mark.xfail(strict=True, reason=f"SEC-{n}: {text}")


def bug(n: int, text: str):
    if n in FIXED_BUG:
        return _REGRESSION
    return pytest.mark.xfail(strict=True, reason=f"BUG-{n}: {text}")


def _ids(resp):
    return sorted(r["id"] for r in resp.json())


@pytest.fixture
def two(anemia, nurse, other_nurse):
    """Datos de DOS enfermeras: respuestas e imports de cada una."""
    return {
        "mine": make_anemia_response(anemia, nurse, district="Lima", dni="70000001"),
        "theirs": make_anemia_response(anemia, other_nurse, district="Cusco", dni="70000002"),
        "imp_mine": FormImportTaskFactory(form=anemia["form"], uploader=nurse),
        "imp_theirs": FormImportTaskFactory(form=anemia["form"], uploader=other_nurse),
    }


@pytest.fixture
def nurse_isolation(settings):
    settings.NURSE_SEES_ONLY_OWN = True


def test_default_nurse_sees_all_responses_like_before(two, nurse, api_client, settings):
    """Por defecto (NURSE_SEES_ONLY_OWN=False) se conserva el comportamiento histórico."""
    settings.NURSE_SEES_ONLY_OWN = False
    expected = sorted([two["mine"].id, two["theirs"].id])
    assert _ids(api_client(nurse).get(FR)) == expected
    assert _ids(api_client(nurse).get(f"{FR}my-responses/")) == expected
    assert api_client(nurse).get(f"{FR}{two['theirs'].id}/").status_code == 200
    assert _ids(api_client(nurse).get(IMP)) == sorted([two["imp_mine"].id, two["imp_theirs"].id])


def test_default_nurse_still_cannot_delete_foreign(two, nurse, api_client, settings):
    settings.NURSE_SEES_ONLY_OWN = False
    assert api_client(nurse).delete(f"{FR}{two['theirs'].id}/").status_code == 403
    assert api_client(nurse).delete(f"{IMP}{two['imp_theirs'].id}/").status_code == 403


# ===========================================================================
# SEC-1: aislamiento por enfermera (con NURSE_SEES_ONLY_OWN=True) (util/query_utils.py tiene un `return queryset`
# temprano; get_object() de form-response y answers_detail no filtran por dueño)
# ===========================================================================


@sec(1, "la enfermera debe ver solo sus FormResponses en el listado")
def test_sec1_nurse_list_only_own(nurse_isolation, two, nurse, api_client):
    assert _ids(api_client(nurse).get(FR)) == [two["mine"].id]


@sec(1, "my-responses debe devolver solo las de la enfermera autenticada")
def test_sec1_nurse_my_responses_only_own(nurse_isolation, two, nurse, api_client):
    assert _ids(api_client(nurse).get(f"{FR}my-responses/")) == [two["mine"].id]


def test_sec1_guard_admin_sees_all_responses(nurse_isolation, two, app_admin, api_client):
    assert _ids(api_client(app_admin).get(FR)) == sorted([two["mine"].id, two["theirs"].id])
    assert _ids(api_client(app_admin).get(f"{FR}my-responses/")) == sorted([two["mine"].id, two["theirs"].id])


@sec(1, "retrieve de una respuesta ajena debe dar 403/404")
def test_sec1_nurse_cannot_retrieve_foreign(nurse_isolation, two, nurse, api_client):
    assert api_client(nurse).get(f"{FR}{two['theirs'].id}/").status_code in (403, 404)


@sec(1, "PUT/PATCH sobre respuesta ajena debe dar 403/404 y no modificar")
@pytest.mark.parametrize("method", ["put", "patch"])
def test_sec1_nurse_cannot_update_foreign(nurse_isolation, method, two, nurse, api_client, anemia):
    payload = {"form": anemia["form"].id, "status": "archived", "answers": []}
    resp = getattr(api_client(nurse), method)(f"{FR}{two['theirs'].id}/", payload, format="json")
    two["theirs"].refresh_from_db()
    assert resp.status_code in (403, 404)
    assert two["theirs"].status == "submitted"


def test_sec1_guard_nurse_cannot_read_foreign_answers(nurse_isolation, two, nurse, api_client):
    assert api_client(nurse).get(f"{FR}{two['theirs'].id}/answers/").status_code in (403, 404)


@sec(1, "el admin (user_type ADMIN, sin is_staff) debe poder leer {pk}/answers de cualquiera")
def test_sec1_admin_can_read_any_answers(nurse_isolation, two, app_admin, api_client):
    assert api_client(app_admin).get(f"{FR}{two['mine'].id}/answers/").status_code == 200


@sec(1, "my-responses-by-location debe contar solo las de la enfermera")
def test_sec1_nurse_by_location_only_own(nurse_isolation, two, nurse, api_client):
    rows = api_client(nurse).get(f"{FR}my-responses-by-location/").json()
    assert [(r["district"], r["children"]) for r in rows] == [("Lima", 1)]


@sec(1, "total-responses-by-location debe contar solo las de la enfermera")
def test_sec1_nurse_total_only_own(nurse_isolation, two, nurse, api_client):
    assert api_client(nurse).get(f"{FR}total-responses-by-location/").json()[0]["children"] == 1


@sec(1, "export-excel-by-location no debe incluir respuestas de otras enfermeras")
def test_sec1_nurse_export_by_location_only_own(nurse_isolation, two, nurse, api_client):
    resp = api_client(nurse).get(f"{FR}export-excel-by-location/?district=all&month=all&year=all")
    assert resp.status_code == 200
    ids = [row[0] for row in xlsx_rows(resp.content)[1:]]
    assert ids == [str(two["mine"].id)]


@sec(1, "export-excel-by-location de datos solo ajenos debe dar 204")
def test_sec1_nurse_export_by_location_foreign_only_is_204(nurse_isolation, two, nurse, api_client):
    assert api_client(nurse).get(f"{FR}export-excel-by-location/?district=Cusco&month=3&year=2026").status_code == 204


def test_sec1_guard_admin_sees_all_in_analytics(nurse_isolation, two, app_admin, api_client):
    rows = api_client(app_admin).get(f"{FR}my-responses-by-location/").json()
    assert sorted((r["district"], r["children"]) for r in rows) == [("Cusco", 1), ("Lima", 1)]
    assert api_client(app_admin).get(f"{FR}total-responses-by-location/").json()[0]["children"] == 2


@sec(1, "el admin debe poder filtrar por ?nurse_id= (query_utils lo ignora por el return temprano)")
def test_sec1_admin_nurse_id_filter_on_responses(nurse_isolation, two, app_admin, other_nurse, api_client):
    resp = api_client(app_admin).get(f"{FR}?nurse_id={other_nurse.id}")
    assert _ids(resp) == [two["theirs"].id]


@sec(1, "la enfermera debe ver solo sus imports")
def test_sec1_nurse_imports_list_only_own(nurse_isolation, two, nurse, api_client):
    assert _ids(api_client(nurse).get(IMP)) == [two["imp_mine"].id]


@sec(1, "retrieve de un import ajeno debe dar 403/404")
def test_sec1_nurse_cannot_retrieve_foreign_import(nurse_isolation, two, nurse, api_client):
    assert api_client(nurse).get(f"{IMP}{two['imp_theirs'].id}/").status_code in (403, 404)


def test_sec1_guard_nurse_cannot_destroy_foreign_import(nurse_isolation, two, nurse, api_client):
    assert api_client(nurse).delete(f"{IMP}{two['imp_theirs'].id}/").status_code in (403, 404)
    assert FormImportTask.objects.filter(pk=two["imp_theirs"].pk).exists()


@sec(1, "delete-all de una enfermera debe borrar solo sus imports")
def test_sec1_nurse_delete_all_imports_only_own(nurse_isolation, two, nurse, api_client):
    resp = api_client(nurse).delete(f"{IMP}delete-all/")
    assert resp.status_code == 200
    assert list(FormImportTask.objects.values_list("pk", flat=True)) == [two["imp_theirs"].pk]


@sec(1, "admin con ?nurse_id= debe borrar solo los imports de esa enfermera")
def test_sec1_admin_delete_all_imports_for_one_nurse(nurse_isolation, two, app_admin, other_nurse, api_client):
    resp = api_client(app_admin).delete(f"{IMP}delete-all/?nurse_id={other_nurse.id}")
    assert resp.status_code == 200
    assert list(FormImportTask.objects.values_list("pk", flat=True)) == [two["imp_mine"].pk]


# ===========================================================================
# SEC-2: delete-by-nurse sin nurse_id borra TODO
# ===========================================================================


def test_delete_by_nurse_without_nurse_id_deletes_all_for_admin(two, app_admin, api_client):
    """Comportamiento intencional: lo usa el botón "Eliminar todo" de la app móvil."""
    resp = api_client(app_admin).delete(f"{FR}delete-by-nurse/")
    assert resp.status_code == 200
    assert FormResponse.objects.count() == 0


def test_delete_by_nurse_is_admin_only(two, nurse, api_client):
    assert api_client(nurse).delete(f"{FR}delete-by-nurse/").status_code == 403
    assert FormResponse.objects.count() == 2


# ===========================================================================
# SEC-3: information/event (escrituras publicas) y /api/test/* destructivos
# ===========================================================================

WRITES = [
    ("post", "/api/information/", {"title": "x"}, None),
    ("put", "/api/information/{pk}/", {"title": "y"}, "info"),
    ("patch", "/api/information/{pk}/", {"title": "z"}, "info"),
    ("delete", "/api/information/{pk}/", None, "info"),
    ("post", "/api/event/", {"title": "x"}, None),
    ("put", "/api/event/{pk}/", {"title": "y"}, "event"),
    ("patch", "/api/event/{pk}/", {"title": "z"}, "event"),
    ("delete", "/api/event/{pk}/", None, "event"),
]


@sec(3, "escrituras de information/event deben exigir admin (hoy AllowAny)")
@pytest.mark.parametrize("who", ["anonymous", "patient", "nurse"])
@pytest.mark.parametrize(("method", "url", "body", "target"), WRITES, ids=lambda v: str(v)[:30])
def test_sec3_information_event_writes_require_admin(method, url, body, target, who, request, api_client, deterministic_ids):
    objs = {"info": Information.objects.create(title="i"), "event": Event.objects.create(title="e")}
    user = None if who == "anonymous" else request.getfixturevalue({"patient": "patient_user", "nurse": "nurse"}[who])
    url = url.format(pk=objs[target].pk if target else 0)
    kwargs = {"data": body, "format": "json"} if body is not None else {}
    resp = getattr(api_client(user), method)(url, **kwargs)
    assert resp.status_code in (401, 403)
    assert Information.objects.count() == 1 and Event.objects.count() == 1
    objs["info"].refresh_from_db()
    assert objs["info"].title == "i"


@pytest.mark.parametrize("url", ["/api/information/", "/api/event/", "/api/event/by-date/?year=2026"])
def test_sec3_guard_reads_remain_public(url, api_client, deterministic_ids):
    assert api_client().get(url).status_code == 200


TEST_ENDPOINTS = [
    "/api/test/generate-events/?year=2026&month=2",
    "/api/test/generate-default-info/",
    "/api/test/put-all-question-not-required/",
]


@sec(3, "/api/test/* (destructivos) no deben existir en produccion: 404")
@pytest.mark.parametrize("who", ["anonymous", "admin"])
@pytest.mark.parametrize("url", TEST_ENDPOINTS)
def test_sec3_test_endpoints_not_available(url, who, request, api_client, deterministic_ids):
    user = None if who == "anonymous" else request.getfixturevalue("app_admin")
    assert api_client(user).post(url).status_code == 404


# ===========================================================================
# SEC-4: sync de paciente pisa usuarios NURSE/ADMIN que comparten DNI
# ===========================================================================


@sec(4, "un DNI que coincide con un NURSE/ADMIN no debe modificar a ese usuario")
@pytest.mark.parametrize("factory", [NurseFactory, AdminFactory], ids=["nurse", "admin"])
def test_sec4_patient_sync_does_not_touch_staff_users(factory, anemia, nurse, api_client):
    victim = factory(
        email="victima@geoanemia.test", username="90000001", first_name="Original", last_name="Apellido",
    )  # fmt: skip
    answers = valid_answers(
        anemia["q"], dni="90000001", first_name="Hack", last_name="Atacante", email="evil@example.com",
        birthdate="2000-02-02",
    )  # fmt: skip
    resp = api_client(nurse).post(FR, {"form": anemia["form"].id, "answers": answers}, format="json")
    assert resp.status_code < 500
    victim.refresh_from_db()
    assert (victim.email, victim.first_name, victim.last_name) == ("victima@geoanemia.test", "Original", "Apellido")
    assert victim.birthdate is None
    assert victim.user_type != User.UserType.PATIENT


# ===========================================================================
# SEC-5: usuarios inactivos
# ===========================================================================


@sec(5, "un usuario inactivo no debe poder iniciar sesion (mismo 400 que credenciales invalidas)")
def test_sec5_inactive_user_cannot_login(nurse, api_client):
    from geoanemia_back.users.tests.factories import DEFAULT_PASSWORD

    nurse.is_active = False
    nurse.save()
    client = api_client()
    resp = client.post("/api/users/login/", {"email": nurse.email, "password": DEFAULT_PASSWORD}, format="json")
    wrong = client.post("/api/users/login/", {"email": nurse.email, "password": "mal"}, format="json")
    assert resp.status_code == 400
    assert resp.json() == wrong.json() == {"error": "Invalid credentials"}


@sec(5, "un token emitido antes de desactivar al usuario no debe seguir sirviendo")
def test_sec5_inactive_user_token_rejected(nurse, api_client):
    client = api_client(nurse)
    assert client.get("/api/survey/form/").status_code == 200
    nurse.is_active = False
    nurse.save()
    assert client.get("/api/survey/form/").status_code in (401, 403)


# ===========================================================================
# SEC-6: header Authorization sin token => 500
# ===========================================================================


@sec(6, "'Authorization: Bearer' sin token debe dar 403, no 500")
@pytest.mark.parametrize("header", ["Bearer", "x"])
def test_sec6_authorization_header_without_token(header, api_client, deterministic_ids):
    client = api_client()
    client.credentials(HTTP_AUTHORIZATION=header)
    assert client.get("/api/survey/form/").status_code == 403


# ===========================================================================
# SEC-7: validacion numerica / payload con question_id duplicado
# ===========================================================================


@sec(7, "NaN/Infinity en una pregunta numerica decimal debe dar 400")
@pytest.mark.parametrize("value", ["NaN", "nan", "Infinity", "-Infinity", "inf"])
def test_sec7_non_finite_decimal_is_400(value, anemia, nurse, api_client):
    answers = valid_answers(anemia["q"], hb=value)
    resp = api_client(nurse).post(FR, {"form": anemia["form"].id, "answers": answers}, format="json")
    assert resp.status_code == 400


def test_sec7_guard_nan_on_integer_question_is_400(anemia, nurse, api_client):
    q_int = QuestionFactory(form=anemia["form"], question_text="Hijos", integer=True)
    answers = [*valid_answers(anemia["q"]), {"question_id": q_int.id, "value": "NaN"}]
    resp = api_client(nurse).post(FR, {"form": anemia["form"].id, "answers": answers}, format="json")
    assert resp.status_code == 400


@sec(7, "Infinity en una pregunta numerica entera debe dar 400 (hoy 500: InvalidOperation)")
@pytest.mark.parametrize("value", ["Infinity", "-Infinity"])
def test_sec7_non_finite_integer_is_400(value, anemia, nurse, api_client):
    q_int = QuestionFactory(form=anemia["form"], question_text="Hijos", integer=True)
    answers = [*valid_answers(anemia["q"]), {"question_id": q_int.id, "value": value}]
    resp = api_client(nurse).post(FR, {"form": anemia["form"].id, "answers": answers}, format="json")
    assert resp.status_code == 400


@sec(7, "question_id duplicado en answers debe dar 400, no 500 (IntegrityError)")
def test_sec7_duplicate_question_id_is_400(anemia, nurse, api_client):
    answers = [*valid_answers(anemia["q"]), {"question_id": anemia["q"]["hb"].id, "value": "11"}]
    resp = api_client(nurse).post(FR, {"form": anemia["form"].id, "answers": answers}, format="json")
    assert resp.status_code == 400
    assert FormResponse.objects.count() == 0


# ===========================================================================
# BUG-1: serializers de users referencian ``name`` (no existe en User)
# ===========================================================================


@bug(1, "UserViewSet.me => 500: UserSerializer declara field 'name' inexistente (users/api/serializers.py:9)")
def test_bug1_users_me(app_admin, api_client):
    resp = api_client(app_admin).get("/api/users/me/")
    assert resp.status_code == 200


@bug(1, "signup => 500: SignupSerializer declara 'name' (users/api/serializers.py:28)")
def test_bug1_signup(api_client, deterministic_ids):
    resp = api_client().post("/api/users/signup/", {"email": "nuevo@geoanemia.test", "password": "secreto1"}, format="json")
    assert resp.status_code == 201
    assert set(resp.json()) == {"refresh", "access"}
    assert User.objects.filter(email="nuevo@geoanemia.test").exists()


@bug(1, "profile GET/PUT => 500: ProfileSerializer declara 'name' (users/api/serializers.py:40)")
def test_bug1_profile(app_admin, api_client):
    client = api_client(app_admin)
    got = client.get("/api/users/profile/")
    assert got.status_code == 200
    assert got.json()["email"] == app_admin.email


@bug(1, "users list/retrieve => 500 por el mismo serializer")
def test_bug1_users_list_and_retrieve(app_admin, api_client):
    client = api_client(app_admin)
    assert client.get("/api/users/").status_code == 200
    assert client.get(f"/api/users/{app_admin.id}/").status_code == 200



# ===========================================================================
# BUG-2/3: exportaciones
# ===========================================================================


@bug(2, "?format=csv => 404: DRF reserva el query param 'format' (URL_FORMAT_OVERRIDE); el 400/CSV del view es inalcanzable")
def test_bug2_export_csv_via_format_param(anemia, nurse, api_client):
    fr = make_anemia_response(anemia, nurse)
    resp = api_client(nurse).get(f"{FR}{fr.id}/export-excel/?format=csv")
    assert resp.status_code == 200
    assert resp.headers["Content-Type"].startswith("text/csv")


@bug(2, "?format=csv en export-template => 404 (mismo motivo)")
def test_bug2_export_template_csv_via_format_param(anemia, nurse, api_client):
    resp = api_client(nurse).get(f"/api/survey/form/{anemia['form'].id}/export-template/?format=csv")
    assert resp.status_code == 200
    assert resp.headers["Content-Type"].startswith("text/csv")


@bug(3, "export de datos en json => 500: DataFrame.write_json(row_oriented=...) no existe en polars 1.38.1 (strategies.py)")
def test_bug3_export_data_json(anemia, nurse, api_client):
    import json

    fr = make_anemia_response(anemia, nurse)
    resp = api_client(nurse).get(f"{FR}{fr.id}/export-excel/?format=json")
    assert resp.status_code == 200
    assert isinstance(json.loads(resp.content), list)


# ===========================================================================
# BUG-4: payload sin ``answers``
# ===========================================================================


@bug(4, "POST form-response sin 'answers' => 500 (TypeError en format_nested_answer_errors); debe ser 400")
def test_bug4_create_without_answers_is_400(anemia, nurse, api_client):
    resp = api_client(nurse).post(FR, {"form": anemia["form"].id}, format="json")
    assert resp.status_code == 400


@bug(4, "POST form-response vacio => 500; debe ser 400")
def test_bug4_create_empty_payload_is_400(anemia, nurse, api_client):
    assert api_client(nurse).post(FR, {}, format="json").status_code == 400


# ===========================================================================
# BUG-5: pacientes importados masivamente quedan sin patient_identifier
# ===========================================================================


@bug(5, "import masivo usa bulk_create (sin save/pre_save): paciente sin patient_identifier y respuesta sin identifier")
def test_bug5_imported_patients_get_identifier_like_manual_create(anemia, nurse, api_client):
    from django.core.files.uploadedfile import SimpleUploadedFile

    csv = (
        "Fecha Registro,Distrito,DNI,Nombres,Apellidos,Fecha de nacimiento,Hemoglobina\n"
        ",Lima,12345678,Ana,Gomez,2023-05-01,11.2\n"
    )
    api_client(nurse).post(
        f"/api/survey/form/{anemia['form'].id}/import/",
        {"file": SimpleUploadedFile("d.csv", csv.encode())},
        format="multipart",
    )
    fr = FormResponse.objects.get()
    assert fr.patient.patient_identifier == "AG-12345678-20230501"
    assert fr.identifier == "AG-12345678-20230501"


# ===========================================================================
# BUG-6: signals de survey nunca se registran (no hay apps.py ni import)
# ===========================================================================


@bug(6, "survey/signals.py nunca se importa: al borrar un FormImportTask los archivos quedan huerfanos en disco")
def test_bug6_deleting_import_task_removes_files(anemia, nurse, api_client):
    import os

    task = FormImportTaskFactory(form=anemia["form"], uploader=nurse)
    path = task.original_file.path
    assert os.path.exists(path)
    assert api_client(nurse).delete(f"{IMP}{task.id}/").status_code == 200
    assert not os.path.exists(path)


# ===========================================================================
# BUG-7: filtro de distrito aplica a cualquier respuesta, no solo a la pregunta pk=1
# ===========================================================================


@bug(7, "response_analytics: filter(question__id=1) y filter(value=district) son joins distintos; district=X matchea cualquier respuesta")
def test_bug7_district_filter_only_matches_location_question(anemia, nurse, api_client):
    make_anemia_response(anemia, nurse, district="Lima", notes="Cusco")  # 'Cusco' en Observaciones
    rows = api_client(nurse).get(f"{FR}total-responses-by-location/?district=Cusco").json()
    assert rows[0]["children"] == 0


# ===========================================================================
# BUG-8: pacientes creados desde respuestas quedan con password '' (usable)
# ===========================================================================


@bug(8, "patient_sync_service: get_or_create sin set_unusable_password => password '' considerado 'usable' (endurecimiento)")
def test_bug8_synced_patients_have_unusable_password(anemia, nurse, api_client):
    api_client(nurse).post(FR, {"form": anemia["form"].id, "answers": valid_answers(anemia["q"])}, format="json")
    assert not User.objects.get(username="70099798").has_usable_password()
