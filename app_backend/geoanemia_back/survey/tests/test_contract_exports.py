"""Contrato de las exportaciones (xlsx por API; csv/json via estrategias).

Hallazgos que se congelan aqui como comportamiento ACTUAL (los desviados estan
como xfail en ``test_known_bugs.py``):

* Por API solo se alcanza el formato por defecto (xlsx) y ``?format=json``
  (la plantilla; el export de datos json da 500). ``?format=csv`` es 404 porque
  DRF reserva el query param ``format`` para negociacion de contenido.
* El export por localizacion incluye columnas de preguntas inactivas; el export
  de una sola respuesta no.
"""

import datetime as dt
import re

import pytest

from geoanemia_back.survey.models import FormResponse
from geoanemia_back.survey.models import Question
from geoanemia_back.survey.services.exports.factory import ExportFactory
from geoanemia_back.survey.tests.factories import make_anemia_response
from geoanemia_back.survey.tests.helpers import XLSX_CT
from geoanemia_back.survey.tests.helpers import attachment_filename
from geoanemia_back.survey.tests.helpers import describe_file

pytestmark = pytest.mark.django_db

BASE = "/api/survey/form-response/"


@pytest.fixture
def exp(anemia, nurse, other_nurse):
    from geoanemia_back.users.tests.factories import PatientFactory

    patient = PatientFactory(username="70000001", first_name="Ana", last_name="Gomez")
    r1 = make_anemia_response(
        anemia, nurse, district="Lima", dni="70000001", first_name="Ana", last_name="Gomez",
        created=dt.datetime(2026, 2, 10, 9, 30, tzinfo=dt.timezone.utc), patient=patient,
        identifier="AG-70000001-20230101", notes="Con, coma y \"comillas\"", hb="11.2",
    )  # fmt: skip
    r2 = make_anemia_response(
        anemia, nurse, district="Lima", dni="70000002", first_name="Luis", last_name="Diaz",
        birthdate="2023-06-15", created=dt.datetime(2026, 2, 20, 8, 0, tzinfo=dt.timezone.utc),
    )  # fmt: skip
    r3 = make_anemia_response(
        anemia, other_nurse, district="Cusco", dni="70000003", first_name="Eva", last_name="Rios",
        created=dt.datetime(2026, 3, 1, 8, 0, tzinfo=dt.timezone.utc),
    )  # fmt: skip
    return {"anemia": anemia, "r1": r1, "r2": r2, "r3": r3}


# ----------------------------- single response ----------------------------


def test_export_excel_single_response(exp, nurse, api_client, snapshot):
    resp = api_client(nurse).get(f"{BASE}{exp['r1'].id}/export-excel/")
    assert resp.status_code == 200
    assert resp.headers["Content-Type"] == XLSX_CT
    snapshot.assert_match(describe_file(resp, kind="xlsx"))
    assert re.fullmatch(
        r"Response_AG-70000001-20230101_\d{2}_\d{2}_\d{4}_\d{4}\.xlsx", attachment_filename(resp)
    )


def test_export_excel_without_identifier_uses_id_in_filename(exp, nurse, api_client):
    resp = api_client(nurse).get(f"{BASE}{exp['r2'].id}/export-excel/")
    assert attachment_filename(resp).startswith(f"Response_{exp['r2'].id}_")


def test_export_excel_historical_age_is_computed_from_patient_birthdate(exp, nurse, api_client):
    """Si falta la respuesta de 'Edad (meses)', se calcula con la fecha del paciente."""
    from geoanemia_back.survey.tests.helpers import xlsx_rows

    resp = api_client(nurse).get(f"{BASE}{exp['r1'].id}/export-excel/")
    headers, row = xlsx_rows(resp.content)
    # patient.birthdate=2024-01-10 -> response.created=2026-02-10 => 25 meses
    assert row[headers.index("Edad (meses)")] == "25"


def test_export_excel_unknown_id_404(exp, nurse, api_client, snapshot):
    resp = api_client(nurse).get(f"{BASE}99999/export-excel/")
    snapshot.response(resp)


# ------------------------------ by location -------------------------------


def test_export_by_location_xlsx(exp, app_admin, api_client, snapshot):
    resp = api_client(app_admin).get(f"{BASE}export-excel-by-location/?district=Lima&month=2&year=2026")
    assert resp.status_code == 200
    assert resp.headers["Content-Type"] == XLSX_CT
    snapshot.assert_match(describe_file(resp, kind="xlsx"))
    assert re.fullmatch(r"Reporte_Lima_2_2026_\d{2}_\d{2}_\d{4}_\d{4}\.xlsx", attachment_filename(resp))


def test_export_by_location_all_params(exp, app_admin, api_client, snapshot):
    resp = api_client(app_admin).get(f"{BASE}export-excel-by-location/?district=all&month=all&year=all")
    snapshot.assert_match(describe_file(resp, kind="xlsx"))
    assert attachment_filename(resp).startswith("Reporte_Todos_all_all_")


def test_export_by_location_no_data_is_204(exp, app_admin, api_client, snapshot):
    resp = api_client(app_admin).get(f"{BASE}export-excel-by-location/?district=Puno&month=2&year=2026")
    snapshot.response(resp)
    assert resp.content == b""


@pytest.mark.parametrize("query", ["", "district=Lima", "district=Lima&month=2", "month=2&year=2026"], ids=str)
def test_export_by_location_missing_params_is_400(query, exp, app_admin, api_client, snapshot):
    snapshot.response(api_client(app_admin).get(f"{BASE}export-excel-by-location/?{query}"))


# --------------------- strategies (csv / json exact) ----------------------


def _questions(anemia):
    return list(Question.objects.filter(form=anemia["form"], is_active=True).order_by("order"))


def test_strategy_data_csv_exact(exp, snapshot):
    responses = list(FormResponse.objects.filter(pk__in=[exp["r1"].pk, exp["r2"].pk]).order_by("pk"))
    buf = ExportFactory.get_strategy("data", "csv").generate("x.csv", data=responses, questions=_questions(exp["anemia"]))
    snapshot.assert_match({"csv": buf.getvalue().decode("utf-8")})


def test_strategy_data_csv_no_rows_has_headers_only(exp):
    buf = ExportFactory.get_strategy("data", "csv").generate("x.csv", data=[], questions=_questions(exp["anemia"]))
    lines = buf.getvalue().decode().splitlines()
    assert len(lines) == 1
    assert lines[0].startswith("ID,Fecha Registro,Formulario,Enfermera,Identificador Paciente,Distrito,DNI")


def test_strategy_data_xlsx_via_polars(exp):
    from geoanemia_back.survey.tests.helpers import xlsx_rows

    responses = list(FormResponse.objects.filter(pk=exp["r1"].pk))
    buf = ExportFactory.get_strategy("data", "excel").generate("x.xlsx", data=responses, questions=_questions(exp["anemia"]))
    rows = xlsx_rows(buf.getvalue())
    assert rows[0][:5] == ["ID", "Fecha Registro", "Formulario", "Enfermera", "Identificador Paciente"]
    assert rows[1][1] == "2026-02-10 09:30"


def test_strategy_data_rejects_non_iterable(exp):
    with pytest.raises(ValueError, match="QuerySet o una Lista"):
        ExportFactory.get_strategy("data", "csv").generate("x.csv", data="nope", questions=[])


@pytest.mark.parametrize("fmt", ["csv", "json"])
def test_strategy_template_plain_exact(fmt, exp, snapshot):
    buf = ExportFactory.get_strategy("template", fmt).generate(f"t.{fmt}", data=None, questions=_questions(exp["anemia"]))
    snapshot.assert_match({"content": buf.getvalue().decode("utf-8")})


def test_strategy_factory_rejects_unknown_combinations():
    with pytest.raises(ValueError, match="Combinación no soportada"):
        ExportFactory.get_strategy("data", "xml")
    with pytest.raises(ValueError, match="Combinación no soportada"):
        ExportFactory.get_strategy("template", "pdf")
