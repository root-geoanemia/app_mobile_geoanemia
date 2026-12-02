"""Contrato de /api/survey/form-response/ (CRUD, listados, analytics).

Los escenarios con varias enfermeras se consultan como ADMIN o usan datos de una
sola enfermera, para no depender del aislamiento por enfermera (SEC-1, ver
``test_known_bugs.py``).
"""

import datetime as dt

import pytest

from geoanemia_back.survey.models import Answer
from geoanemia_back.survey.models import FormResponse
from geoanemia_back.survey.tests.factories import make_anemia_response
from geoanemia_back.survey.tests.factories import valid_answers
from geoanemia_back.users.models import User

pytestmark = pytest.mark.django_db

BASE = "/api/survey/form-response/"


def _post(client, anemia, answers=None, **extra):
    payload = {"form": anemia["form"].id, "answers": answers if answers is not None else valid_answers(anemia["q"])}
    payload.update(extra)
    return client.post(BASE, payload, format="json")


@pytest.fixture
def scenario(anemia, nurse, other_nurse):
    """3 respuestas en distintas fechas/distritos de 2 enfermeras."""
    from geoanemia_back.users.tests.factories import PatientFactory

    p1 = PatientFactory(username="70000001", first_name="Ana", last_name="Gomez")
    p2 = PatientFactory(username="70000002", first_name="Luis", last_name="Diaz")
    r1 = make_anemia_response(
        anemia, nurse, district="Lima", dni="70000001", first_name="Ana", last_name="Gomez",
        created=dt.datetime(2026, 1, 5, 10, 0, tzinfo=dt.timezone.utc), patient=p1,
        identifier="AG-70000001-20230101", notes="Control mensual",
    )  # fmt: skip
    r2 = make_anemia_response(
        anemia, nurse, district="Lima", dni="70000002", first_name="Luis", last_name="Diaz",
        birthdate="2023-06-15", created=dt.datetime(2026, 2, 10, 9, 30, tzinfo=dt.timezone.utc),
        patient=p2, identifier="LD-70000002-20230615",
    )  # fmt: skip
    r3 = make_anemia_response(
        anemia, other_nurse, district="Cusco", dni="70000003", first_name="Eva", last_name="Rios",
        birthdate=None, created=dt.datetime(2026, 2, 20, 8, 0, tzinfo=dt.timezone.utc),
    )  # fmt: skip
    return {"r1": r1, "r2": r2, "r3": r3, "p1": p1, "p2": p2}


# ------------------------------- create ---------------------------------


def test_create_ok(anemia, nurse, api_client, snapshot):
    resp = _post(api_client(nurse), anemia)
    snapshot.response(resp)
    fr = FormResponse.objects.get(pk=resp.json()["id"])
    assert fr.user == nurse
    assert fr.status == "submitted"
    assert fr.answers.count() == 14


def test_create_syncs_patient_from_answers(anemia, nurse, api_client, snapshot):
    resp = _post(api_client(nurse), anemia)
    fr = FormResponse.objects.select_related("patient").get(pk=resp.json()["id"])
    patient = fr.patient
    snapshot.assert_match(
        {
            "form_response": {"identifier": fr.identifier, "patient_id": fr.patient_id},
            "patient": {
                "username": patient.username,
                "user_type": patient.user_type,
                "first_name": patient.first_name,
                "last_name": patient.last_name,
                "birthdate": str(patient.birthdate),
                "email": patient.email,
                "patient_identifier": patient.patient_identifier,
                "is_active": patient.is_active,
                "has_usable_password": patient.has_usable_password(),
                "password_is_blank": patient.password == "",
            },
            "users_total": User.objects.count(),
        }
    )


def test_create_same_dni_updates_existing_patient(anemia, nurse, api_client, snapshot):
    client = api_client(nurse)
    first = _post(client, anemia)
    again = _post(
        client, anemia,
        valid_answers(anemia["q"], first_name="Juan Carlos Alberto", birthdate="2023-12-31", email=None),
    )  # fmt: skip
    patients = User.objects.filter(username="70099798")
    assert patients.count() == 1
    p = patients.get()
    snapshot.assert_match(
        {
            "first": first.json(),
            "second": again.json(),
            "patient": {
                "first_name": p.first_name,
                "last_name": p.last_name,
                "birthdate": str(p.birthdate),
                "email": p.email,
                "patient_identifier": p.patient_identifier,
            },
        }
    )


def test_create_without_required_answers_is_accepted(anemia, nurse, api_client, snapshot):
    """Hoy NO se exige que se respondan las preguntas obligatorias omitidas."""
    only_hb = [{"question_id": anemia["q"]["hb"].id, "value": "9.9"}]
    resp = _post(api_client(nurse), anemia, only_hb)
    snapshot.response(resp)
    assert FormResponse.objects.get(pk=resp.json()["id"]).patient is None


def test_create_empty_required_value_is_rejected(anemia, nurse, api_client, snapshot):
    resp = _post(api_client(nurse), anemia, valid_answers(anemia["q"], hb=""))
    snapshot.response(resp)


def test_create_by_admin_records_admin_as_author(anemia, app_admin, api_client):
    resp = _post(api_client(app_admin), anemia)
    assert resp.status_code == 201
    assert resp.json()["user"] == app_admin.id


def test_create_ignores_client_supplied_user_and_status(anemia, nurse, other_nurse, api_client):
    resp = _post(api_client(nurse), anemia, user=other_nurse.id, status="draft", identifier="HACK")
    assert resp.status_code == 201
    body = resp.json()
    assert body["user"] == nurse.id
    assert body["status"] == "submitted"
    assert body["identifier"] != "HACK"


# ------------------------------ error shapes ----------------------------


def test_error_invalid_answers_payload(anemia, nurse, api_client, snapshot):
    answers = valid_answers(anemia["q"], location="Marte", hb="abc", dni="123", birthdate="no-fecha")
    snapshot.response(_post(api_client(nurse), anemia, answers))


def test_error_unknown_question(anemia, nurse, api_client, snapshot):
    snapshot.response(_post(api_client(nurse), anemia, [{"question_id": 99999, "value": "x"}]))


def test_error_unknown_form(anemia, nurse, api_client, snapshot):
    resp = api_client(nurse).post(BASE, {"form": 99999, "answers": []}, format="json")
    snapshot.response(resp)


def test_error_missing_question_id_and_value_shapes(anemia, nurse, api_client, snapshot):
    resp = _post(api_client(nurse), anemia, [{"value": "x"}, {"question_id": anemia["q"]["notes"].id}])
    snapshot.response(resp)


def test_error_text_too_long_and_url_and_option(anemia, nurse, api_client, snapshot):
    answers = valid_answers(
        anemia["q"], dni="1234567890", report_url="no es url", supplement="Quizas",
        control_at="ayer",
    )  # fmt: skip
    snapshot.response(_post(api_client(nurse), anemia, answers))


# ------------------------------- list ------------------------------------


def test_list_as_admin(scenario, app_admin, api_client, snapshot):
    snapshot.response(api_client(app_admin).get(BASE))


def test_list_as_owner_with_only_own_data(anemia, nurse, api_client, snapshot):
    make_anemia_response(anemia, nurse, identifier="J-70099798-20240110")
    snapshot.response(api_client(nurse).get(BASE))


@pytest.mark.parametrize(
    "query",
    ["search=Ana", "search=70000002", "search=nurse2", "form_id=1", "form_id=999", "patient_id=PID1"],
    ids=lambda q: q.replace("=", "_"),
)
def test_list_filters_as_admin(query, scenario, app_admin, api_client, snapshot):
    query = query.replace("PID1", str(scenario["p1"].id))
    resp = api_client(app_admin).get(f"{BASE}?{query}")
    snapshot.assert_match({"status": resp.status_code, "ids": [r["id"] for r in resp.json()]})


def test_my_responses_shape_matches_list(scenario, app_admin, api_client, snapshot):
    mine = api_client(app_admin).get(f"{BASE}my-responses/")
    snapshot.response(mine)
    assert mine.json() == api_client(app_admin).get(BASE).json()


def test_list_item_age_uses_frozen_today(anemia, nurse, api_client):
    """age_month se calcula contra ``date.today()`` (congelado: 2026-03-15)."""
    make_anemia_response(anemia, nurse, birthdate="2025-03-16")
    make_anemia_response(anemia, nurse, dni="70000009", birthdate="2025-03-15")
    ages = sorted(r["age_month"] for r in api_client(nurse).get(BASE).json())
    assert ages == ["11 meses", "12 meses"]


# ------------------------------ retrieve ---------------------------------


def test_retrieve(scenario, nurse, api_client, snapshot):
    snapshot.response(api_client(nurse).get(f"{BASE}{scenario['r1'].id}/"))


def test_retrieve_unknown_404(anemia, nurse, api_client, snapshot):
    snapshot.response(api_client(nurse).get(f"{BASE}99999/"))


def test_answers_detail(scenario, nurse, api_client, snapshot):
    resp = api_client(nurse).get(f"{BASE}{scenario['r1'].id}/answers/")
    snapshot.response(resp)
    assert resp.json() == api_client(nurse).get(f"{BASE}{scenario['r1'].id}/").json()


# ------------------------------- update ----------------------------------


def test_put_updates_answer_and_resyncs_patient(anemia, nurse, api_client, snapshot):
    client = api_client(nurse)
    rid = _post(client, anemia).json()["id"]
    q = anemia["q"]
    payload = {
        "form": anemia["form"].id,
        "answers": [
            {"question_id": q["hb"].id, "value": "12.3"},
            {"question_id": q["last_name"].id, "value": "Gonzales Ruiz"},
        ],
    }
    resp = client.put(f"{BASE}{rid}/", payload, format="json")
    fr = FormResponse.objects.get(pk=rid)
    snapshot.assert_match(
        {
            "response": {"status": resp.status_code, "body": resp.json()},
            "identifier_after": fr.identifier,
            "answers": {a.question.question_text: a.value for a in fr.answers.select_related("question")},
        }
    )


def test_patch_without_answers_is_ok(anemia, nurse, api_client, snapshot):
    client = api_client(nurse)
    rid = _post(client, anemia).json()["id"]
    resp = client.patch(f"{BASE}{rid}/", {"status": "reviewed"}, format="json")
    snapshot.response(resp)
    assert FormResponse.objects.get(pk=rid).status == "reviewed"


def test_patch_adds_new_answer(anemia, nurse, api_client):
    client = api_client(nurse)
    rid = _post(client, anemia, [{"question_id": anemia["q"]["hb"].id, "value": "9"}]).json()["id"]
    resp = client.patch(
        f"{BASE}{rid}/", {"answers": [{"question_id": anemia["q"]["notes"].id, "value": "nueva"}]}, format="json"
    )
    assert resp.status_code == 200
    assert Answer.objects.filter(form_response_id=rid).count() == 2


def test_put_invalid_value_error_shape(anemia, nurse, api_client, snapshot):
    client = api_client(nurse)
    rid = _post(client, anemia).json()["id"]
    payload = {"form": anemia["form"].id, "answers": [{"question_id": anemia["q"]["hb"].id, "value": "xx"}]}
    snapshot.response(client.put(f"{BASE}{rid}/", payload, format="json"))


def test_put_missing_form_error_shape(anemia, nurse, api_client, snapshot):
    client = api_client(nurse)
    rid = _post(client, anemia).json()["id"]
    snapshot.response(client.put(f"{BASE}{rid}/", {"answers": []}, format="json"))


# ------------------------------- delete ----------------------------------


def test_destroy_own(scenario, nurse, api_client, snapshot):
    rid = scenario["r1"].id
    resp = api_client(nurse).delete(f"{BASE}{rid}/")
    snapshot.response(resp)
    assert not FormResponse.objects.filter(pk=rid).exists()
    assert not Answer.objects.filter(form_response_id=rid).exists()
    assert User.objects.filter(pk=scenario["p1"].pk).exists()  # el paciente queda


def test_destroy_by_admin_is_forbidden_when_not_author(scenario, app_admin, api_client, snapshot):
    rid = scenario["r1"].id
    resp = api_client(app_admin).delete(f"{BASE}{rid}/")
    snapshot.response(resp)
    assert FormResponse.objects.filter(pk=rid).exists()


def test_delete_all_mine(scenario, nurse, api_client, snapshot):
    resp = api_client(nurse).delete(f"{BASE}delete-all-mine/")
    snapshot.response(resp)
    assert FormResponse.objects.filter(user=nurse).count() == 0
    assert FormResponse.objects.filter(pk=scenario["r3"].pk).exists()  # la ajena sigue


def test_delete_all_mine_when_empty_is_404(anemia, nurse, api_client, snapshot):
    snapshot.response(api_client(nurse).delete(f"{BASE}delete-all-mine/"))


def test_delete_by_nurse_with_nurse_id(scenario, app_admin, other_nurse, api_client, snapshot):
    resp = api_client(app_admin).delete(f"{BASE}delete-by-nurse/?nurse_id={other_nurse.id}")
    snapshot.response(resp)
    assert FormResponse.objects.count() == 2
    assert not FormResponse.objects.filter(user=other_nurse).exists()


def test_delete_by_nurse_with_unknown_nurse_is_404(scenario, app_admin, api_client, snapshot):
    resp = api_client(app_admin).delete(f"{BASE}delete-by-nurse/?nurse_id=99999")
    snapshot.response(resp)
    assert FormResponse.objects.count() == 3


# --------------------------- location analytics ---------------------------


@pytest.mark.parametrize(
    "query",
    ["", "district=Lima", "district=Cusco", "month=2", "year=2026", "district=Lima&month=2&year=2026",
     "district=null&month=undefined&year=", "year=2025"],
    ids=lambda q: q.replace("=", "_").replace("&", "-") or "no_params",
)  # fmt: skip
def test_my_responses_by_location(query, scenario, app_admin, api_client, snapshot):
    snapshot.response(api_client(app_admin).get(f"{BASE}my-responses-by-location/?{query}"))


@pytest.mark.parametrize(
    "query",
    ["", "district=Lima", "district=Cusco", "month=2", "year=2026", "district=Lima&month=1&year=2026", "year=2025"],
    ids=lambda q: q.replace("=", "_").replace("&", "-") or "no_params",
)  # fmt: skip
def test_total_responses_by_location(query, scenario, app_admin, api_client, snapshot):
    snapshot.response(api_client(app_admin).get(f"{BASE}total-responses-by-location/?{query}"))


def test_location_analytics_uses_question_pk_1(anemia, nurse, api_client):
    """Q_ID_LOCATION=1 hardcodeado: otra pregunta mapeada 'location' NO cuenta."""
    from geoanemia_back.survey.tests.factories import QuestionFactory

    other_loc = QuestionFactory(form=anemia["form"], question_text="Otra ubicacion", text=True, location=True)
    fr = make_anemia_response(anemia, nurse, district="Lima")
    Answer.objects.create(form_response=fr, question=other_loc, value="Zona X")
    rows = api_client(nurse).get(f"{BASE}my-responses-by-location/").json()
    assert [r["district"] for r in rows] == ["Lima"]
