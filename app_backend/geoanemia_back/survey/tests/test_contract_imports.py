"""Contrato de la importacion masiva y de /api/survey/imports/.

Celery corre eager (fixture autouse) y el channel layer es en memoria.
Se consultan los imports como ADMIN o con una sola enfermera (SEC-1 aparte).
"""

import io
import json
import os

import openpyxl
import pytest
from asgiref.sync import async_to_sync
from channels.layers import get_channel_layer
from django.core.files.uploadedfile import SimpleUploadedFile
from django.test import TestCase

from geoanemia_back.survey.models import FormImportTask
from geoanemia_back.survey.models import FormResponse
from geoanemia_back.survey.tasks import run_form_import_task
from geoanemia_back.survey.tests.factories import FormFactory
from geoanemia_back.survey.tests.factories import FormImportTaskFactory
from geoanemia_back.survey.tests.factories import QuestionFactory
from geoanemia_back.users.models import User

pytestmark = pytest.mark.django_db

HEADER = ["Fecha Registro", "Distrito", "DNI", "Nombres", "Apellidos", "Fecha de nacimiento", "Hemoglobina"]
GOOD_1 = ["2026-03-01 10:00", "Lima", "12345678", "Ana", "Gomez", "2023-05-01", "11.2"]
GOOD_2 = ["", "Cusco", "87654321", "Luis", "Diaz", "2022-11-30", "9.8"]
BAD_1 = ["", "Marte", "1", "Bea", "Cruz", "2023-05-01", "xx"]


def _csv(rows, header=HEADER) -> bytes:
    import csv

    buf = io.StringIO()
    w = csv.writer(buf)
    w.writerow(header)
    for r in rows:
        w.writerow(r)
    return buf.getvalue().encode("utf-8")


def _upload(client, form, name, content, ctype="application/octet-stream"):
    # La tarea se encola con transaction.on_commit: ejecutamos los callbacks
    # de commit al terminar el request, como pasaría en producción.
    with TestCase.captureOnCommitCallbacks(execute=True):
        return client.post(
            f"/api/survey/form/{form.id}/import/",
            {"file": SimpleUploadedFile(name, content, content_type=ctype)},
            format="multipart",
        )


def test_import_task_is_dispatched_only_after_commit(anemia, nurse, api_client):
    with TestCase.captureOnCommitCallbacks(execute=False) as callbacks:
        resp = api_client(nurse).post(
            f"/api/survey/form/{anemia['form'].id}/import/",
            {"file": SimpleUploadedFile("a.csv", _csv([GOOD_1]))},
            format="multipart",
        )
    assert resp.status_code == 202
    assert len(callbacks) == 1
    task = FormImportTask.objects.get(pk=resp.json()["task_id"])
    assert task.status == FormImportTask.ImportStatus.PENDING  # aún no corrió


def test_import_task_is_idempotent(anemia, nurse, api_client):
    resp = _upload(api_client(nurse), anemia["form"], "a.csv", _csv([GOOD_1]))
    task_id = resp.json()["task_id"]
    before = FormResponse.objects.count()

    run_form_import_task(task_id)  # re-entrega del mensaje

    assert FormResponse.objects.count() == before


def _task_state(task_id) -> dict:
    t = FormImportTask.objects.get(pk=task_id)
    err = None
    if t.error_file:
        with t.error_file.open("rb") as fh:
            err = fh.read().decode("utf-8-sig")
    return {
        "status": t.status, "total_rows": t.total_rows, "successful_rows": t.successful_rows,
        "failed_rows": t.failed_rows, "error_message": t.error_message,
        "original_name": os.path.basename(t.original_file.name),
        "error_file_name": os.path.basename(t.error_file.name) if t.error_file else None,
        "error_file_content": err,
    }  # fmt: skip


def _responses_state() -> list[dict]:
    out = []
    for fr in FormResponse.objects.select_related("patient", "user").order_by("pk"):
        out.append(
            {
                "user": fr.user.email,
                "created": fr.created.isoformat(),
                "status": fr.status,
                "identifier": fr.identifier,
                "patient": fr.patient and {
                    "username": fr.patient.username,
                    "user_type": fr.patient.user_type,
                    "first_name": fr.patient.first_name,
                    "last_name": fr.patient.last_name,
                    "birthdate": str(fr.patient.birthdate),
                    "email": fr.patient.email,
                    "patient_identifier": fr.patient.patient_identifier,
                },
                "answers": {a.question.question_text: a.value for a in fr.answers.select_related("question")},
            }
        )  # fmt: skip
    return out


# ------------------------------ POST import -------------------------------


def test_import_csv_partial_success(anemia, nurse, api_client, snapshot):
    resp = _upload(api_client(nurse), anemia["form"], "data.csv", _csv([GOOD_1, GOOD_2, BAD_1]), "text/csv")
    snapshot.response(resp)
    task_id = resp.json()["task_id"]
    snapshot.assert_match(
        {"task": _task_state(task_id), "responses": _responses_state()}, label="result"
    )


def test_import_json_success(anemia, nurse, api_client, snapshot):
    rows = [dict(zip(HEADER, GOOD_1, strict=True)), dict(zip(HEADER, GOOD_2, strict=True))]
    resp = _upload(api_client(nurse), anemia["form"], "data.json", json.dumps(rows).encode(), "application/json")
    assert resp.status_code == 202
    snapshot.assert_match({"task": _task_state(resp.json()["task_id"]), "responses": _responses_state()})


def test_import_xlsx_skips_help_row_and_normalizes_numbers(anemia, nurse, api_client, snapshot):
    wb = openpyxl.Workbook()
    ws = wb.active
    ws.append(HEADER)
    ws.append(["(AAAA-MM-DD HH:MM) *Obligatorio"] + ["(Texto) *Obligatorio"] * 6)  # fila de ayuda
    ws.append(["2026-03-02 08:00", "Lima", 12345678.0, "Ana", "Gomez", "2023-05-01", 11.2])
    buf = io.BytesIO()
    wb.save(buf)
    resp = _upload(api_client(nurse), anemia["form"], "data.xlsx", buf.getvalue())
    assert resp.status_code == 202
    snapshot.assert_match({"task": _task_state(resp.json()["task_id"]), "responses": _responses_state()})


def test_import_existing_patient_is_reused_not_updated(anemia, nurse, api_client):
    from geoanemia_back.users.tests.factories import PatientFactory

    existing = PatientFactory(username="12345678", first_name="Original", last_name="Nombre")
    _upload(api_client(nurse), anemia["form"], "d.csv", _csv([GOOD_1]))
    existing.refresh_from_db()
    assert existing.first_name == "Original"
    assert FormResponse.objects.get().patient == existing
    assert User.objects.filter(username="12345678").count() == 1


def test_import_empty_file_is_reported_as_error_row(anemia, nurse, api_client, snapshot):
    resp = _upload(api_client(nurse), anemia["form"], "empty.csv", b"")
    snapshot.assert_match(_task_state(resp.json()["task_id"]))


def test_import_form_without_dni_mapping(nurse, api_client, snapshot):
    form = FormFactory(name="Sin DNI")
    QuestionFactory(form=form, question_text="Algo", text=True)
    resp = _upload(api_client(nurse), form, "d.csv", _csv([["x"]], header=["Algo"]))
    snapshot.assert_match(_task_state(resp.json()["task_id"]))


def test_import_corrupt_xlsx_marks_task_failed(anemia, nurse, api_client):
    resp = _upload(api_client(nurse), anemia["form"], "bad.xlsx", b"esto no es un zip")
    state = _task_state(resp.json()["task_id"])
    assert state["status"] == "FAILED"
    assert state["error_message"]
    assert FormResponse.objects.count() == 0


def test_import_json_not_a_list_marks_task_failed(anemia, nurse, api_client):
    resp = _upload(api_client(nurse), anemia["form"], "o.json", b'{"a": 1}')
    state = _task_state(resp.json()["task_id"])
    assert state["status"] == "FAILED"
    assert state["error_message"] == "El archivo JSON debe ser una lista de objetos (Array)."


@pytest.mark.parametrize(
    ("name", "content", "case"),
    [("doc.pdf", b"x", "bad_extension"), ("noext", b"x", "no_extension")],
)
def test_import_rejects_unsupported_extension(name, content, case, anemia, nurse, api_client, snapshot):
    resp = _upload(api_client(nurse), anemia["form"], name, content)
    snapshot.response(resp)
    assert FormImportTask.objects.count() == 0


def test_import_without_file_is_400(anemia, nurse, api_client, snapshot):
    resp = api_client(nurse).post(f"/api/survey/form/{anemia['form'].id}/import/", {}, format="multipart")
    snapshot.response(resp)


def test_import_unknown_form_404(anemia, nurse, api_client, snapshot):
    snapshot.response(
        api_client(nurse).post(
            "/api/survey/form/99999/import/", {"file": SimpleUploadedFile("a.csv", b"x")}, format="multipart"
        )
    )


# ----------------------- task function + websocket ------------------------


def test_task_pushes_status_updates_to_user_group(anemia, nurse, snapshot):
    task = FormImportTaskFactory(
        form=anemia["form"], uploader=nurse, status="PENDING", total_rows=0, successful_rows=0,
        original_file=SimpleUploadedFile("t.csv", _csv([GOOD_1, BAD_1])),
    )  # fmt: skip
    layer = get_channel_layer()
    group = f"user_{nurse.id}_imports"
    async_to_sync(layer.group_add)(group, "test-channel")

    result = run_form_import_task(task.id)

    messages = [async_to_sync(layer.receive)("test-channel") for _ in range(2)]
    assert result == "PARTIAL_SUCCESS"
    snapshot.assert_match(messages)


def test_task_unknown_id_returns_message():
    assert run_form_import_task(424242) == "Tarea no encontrada"


# ------------------------------ /imports/ API -----------------------------


@pytest.fixture
def tasks(anemia, nurse, other_nurse):
    import datetime as dt

    utc = dt.timezone.utc
    # ``created`` explicito y distinto: el listado ordena por -created (evita empates).
    own = FormImportTaskFactory(
        form=anemia["form"], uploader=nurse, created=dt.datetime(2026, 3, 10, 8, 0, tzinfo=utc)
    )
    failed = FormImportTaskFactory(
        form=anemia["form"], uploader=nurse, status="FAILED", error_message="Boom",
        total_rows=0, successful_rows=0, failed_rows=0,
        created=dt.datetime(2026, 3, 11, 8, 0, tzinfo=utc),
    )  # fmt: skip
    return {"own": own, "failed": failed}


def test_imports_list_as_admin(tasks, app_admin, api_client, snapshot):
    snapshot.response(api_client(app_admin).get("/api/survey/imports/"))


def test_imports_list_filter_by_form(tasks, app_admin, api_client):
    other_form = FormFactory(name="Otro")
    FormImportTaskFactory(form=other_form, uploader=app_admin)
    client = api_client(app_admin)
    assert len(client.get("/api/survey/imports/").json()) == 3
    only = client.get(f"/api/survey/imports/?form_id={other_form.id}").json()
    assert [t["form"] for t in only] == [other_form.id]


def test_imports_retrieve(tasks, nurse, api_client, snapshot):
    snapshot.response(api_client(nurse).get(f"/api/survey/imports/{tasks['own'].id}/"))


def test_imports_retrieve_404(tasks, nurse, api_client, snapshot):
    snapshot.response(api_client(nurse).get("/api/survey/imports/99999/"))


def test_imports_mutation_methods_not_allowed(tasks, nurse, api_client, snapshot):
    client = api_client(nurse)
    snapshot.assert_match(
        {
            "post": client.post("/api/survey/imports/", {}, format="json").status_code,
            "put": client.put(f"/api/survey/imports/{tasks['own'].id}/", {}, format="json").status_code,
            "patch": client.patch(f"/api/survey/imports/{tasks['own'].id}/", {}, format="json").status_code,
        }
    )


def test_imports_destroy_own(tasks, nurse, api_client, snapshot):
    task = tasks["own"]
    resp = api_client(nurse).delete(f"/api/survey/imports/{task.id}/")
    snapshot.response(resp)
    assert not FormImportTask.objects.filter(pk=task.pk).exists()


def test_imports_destroy_by_admin_any_task(tasks, app_admin, api_client):
    resp = api_client(app_admin).delete(f"/api/survey/imports/{tasks['own'].id}/")
    assert resp.status_code == 200


def test_imports_delete_all_requires_confirmation_for_admin(tasks, app_admin, api_client, snapshot):
    resp = api_client(app_admin).delete("/api/survey/imports/delete-all/")
    snapshot.response(resp)
    assert FormImportTask.objects.count() == 2


def test_imports_delete_all_confirmed_by_admin(tasks, app_admin, api_client, snapshot):
    resp = api_client(app_admin).delete("/api/survey/imports/delete-all/?confirm_delete_all=true")
    snapshot.response(resp)
    assert FormImportTask.objects.count() == 0


def test_imports_delete_all_by_nurse_own_only_data(tasks, nurse, api_client, snapshot):
    resp = api_client(nurse).delete("/api/survey/imports/delete-all/")
    snapshot.response(resp)
    assert FormImportTask.objects.count() == 0


def test_imports_delete_all_when_empty_is_404(anemia, nurse, api_client, snapshot):
    snapshot.response(api_client(nurse).delete("/api/survey/imports/delete-all/"))
