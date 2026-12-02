import pytest

from geoanemia_back.survey.tests.factories import make_anemia_response
from geoanemia_back.users.tests.factories import PatientFactory

pytestmark = pytest.mark.django_db

URL = "/admin/survey/formresponse/"


@pytest.mark.parametrize("query", ["70000001", "Ana", "enfermera"])
def test_admin_form_response_search_works(query, anemia, nurse, superuser, client):
    make_anemia_response(anemia, nurse, dni="70000001")
    client.force_login(superuser)

    resp = client.get(URL, {"q": query})

    assert resp.status_code == 200


def test_admin_form_response_search_finds_by_patient_dni(anemia, nurse, superuser, client):
    patient = PatientFactory(username="70000001")
    fr = make_anemia_response(anemia, nurse, dni="70000001", patient=patient)
    other = make_anemia_response(anemia, nurse, dni="70000002", patient=PatientFactory(username="70000002"))
    client.force_login(superuser)

    resp = client.get(URL, {"q": "70000001"})

    assert resp.status_code == 200
    html = resp.content.decode()
    assert f"/admin/survey/formresponse/{fr.pk}/change/" in html
    assert f"/admin/survey/formresponse/{other.pk}/change/" not in html
