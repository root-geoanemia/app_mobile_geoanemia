"""Contrato de /api/survey/form/ (list, retrieve, first, export-template)."""

import pytest

from geoanemia_back.survey.tests.factories import FormFactory
from geoanemia_back.survey.tests.factories import QuestionFactory
from geoanemia_back.survey.tests.helpers import XLSX_CT
from geoanemia_back.survey.tests.helpers import describe_file

pytestmark = pytest.mark.django_db

BASE = "/api/survey/form/"


@pytest.fixture
def forms(anemia):
    """Formularios extra que NO deben aparecer: inactivo y sin flag (None)."""
    FormFactory(name="Inactivo", is_active=False)
    FormFactory(name="Sin flag", is_active=None)
    second = FormFactory(name="Segundo formulario activo")
    QuestionFactory(form=second, question_text="Comentario", text=True)
    return anemia


def test_form_list(forms, nurse, api_client, snapshot):
    resp = api_client(nurse).get(BASE)
    snapshot.response(resp)
    names = [f["name"] for f in resp.json()]
    assert names == ["Tamizaje de Anemia", "Segundo formulario activo"]


def test_form_list_same_for_admin(forms, nurse, app_admin, api_client):
    assert api_client(app_admin).get(BASE).json() == api_client(nurse).get(BASE).json()


def test_form_retrieve(forms, nurse, api_client, snapshot):
    resp = api_client(nurse).get(f"{BASE}{forms['form'].id}/")
    snapshot.response(resp)
    # Las preguntas/opciones inactivas no se exponen.
    texts = [q["question_text"] for q in resp.json()["questions"]]
    assert "Pregunta obsoleta" not in texts
    loc = resp.json()["questions"][0]
    assert "Obsoleto" not in [o["value"] for o in loc["options"]]


def test_form_retrieve_inactive_is_404(forms, nurse, api_client, snapshot):
    from geoanemia_back.survey.models import Form

    inactive = Form.objects.get(name="Inactivo")
    snapshot.response(api_client(nurse).get(f"{BASE}{inactive.id}/"))


def test_form_retrieve_unknown_is_404(anemia, nurse, api_client, snapshot):
    snapshot.response(api_client(nurse).get(f"{BASE}99999/"))


def test_form_first(forms, nurse, api_client, snapshot):
    snapshot.response(api_client(nurse).get(f"{BASE}{forms['form'].id}/first/"))


def test_form_question_option_shapes(forms, nurse, api_client):
    """Forma de preguntas por tipo: solo 'list' trae la clave ``options``."""
    qs = api_client(nurse).get(f"{BASE}{forms['form'].id}/").json()["questions"]
    by_type = {}
    for q in qs:
        by_type.setdefault(q["type_question"], q)
    assert "options" in by_type["list"]
    for t in ("text", "number", "date", "datetime", "calculated", "url"):
        assert "options" not in by_type[t], t
    # Dependencia condicional expuesta como ids.
    dep = next(q for q in qs if q["question_text"] == "Tipo de suplemento")
    assert dep["depends_on_question"] is not None
    assert dep["visible_if_option"] is not None


# --------------------------- export-template -----------------------------


def test_export_template_default_is_xlsx(forms, nurse, api_client, snapshot):
    resp = api_client(nurse).get(f"{BASE}{forms['form'].id}/export-template/")
    assert resp.status_code == 200
    assert resp.headers["Content-Type"] == XLSX_CT
    snapshot.assert_match(describe_file(resp, kind="xlsx"))


def test_export_template_json_via_format_param(forms, nurse, api_client, snapshot):
    """``?format=json`` coincide con el renderer JSON de DRF, asi que funciona."""
    resp = api_client(nurse).get(f"{BASE}{forms['form'].id}/export-template/?format=json")
    assert resp.headers["Content-Type"] == "application/json"
    snapshot.assert_match(describe_file(resp, kind="json"))


def test_export_template_unknown_form_404(anemia, nurse, api_client, snapshot):
    snapshot.response(api_client(nurse).get(f"{BASE}99999/export-template/"))
