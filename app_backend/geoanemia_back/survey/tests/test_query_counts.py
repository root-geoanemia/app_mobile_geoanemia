"""Query-count tests (N=1 vs N=20) para los listados mas pesados.

Capturan el numero ACTUAL de queries. Los numeros que crecen con N delatan N+1
(form list: 13 -> 146; form retrieve: 9 -> 28). Al optimizar, BAJAR los valores
de ``EXPECTED_QUERIES`` (abajo, unico lugar).

``django_assert_num_queries`` exige igualdad exacta: si un cambio REDUCE las
queries el test falla a proposito para obligar a actualizar el numero (ratchet).
"""

import pytest

from geoanemia_back.survey.tests.factories import FormFactory
from geoanemia_back.survey.tests.factories import QuestionFactory
from geoanemia_back.survey.tests.factories import QuestionOptionFactory
from geoanemia_back.survey.tests.factories import make_anemia_response

pytestmark = pytest.mark.django_db

# --------------------------------------------------------------------------
# UNICO LUGAR con los conteos esperados.  clave: (escenario, N)
# Incluyen auth JWT (1 query), SAVEPOINT/RELEASE de ATOMIC_REQUESTS, etc.
# --------------------------------------------------------------------------
EXPECTED_QUERIES = {
    ("form_list", 1): 6,
    ("form_list", 20): 6,  # constante: serializers reutilizan el Prefetch de la vista
    ("form_retrieve", 1): 6,
    ("form_retrieve", 20): 6,
    ("form_response_list", 1): 5,
    ("form_response_list", 20): 5,  # ya optimizado con select_related/prefetch
}


def _build_forms(n: int) -> None:
    for i in range(n):
        form = FormFactory(name=f"Form {i}")
        _add_questions(form, 5)


def _add_questions(form, n: int) -> None:
    for i in range(n):
        q = QuestionFactory(form=form, question_text=f"Q{form.pk}-{i}", list_type=True)
        for j in range(3):
            QuestionOptionFactory(question=q, option_text=f"o{j}", value=f"o{j}")


@pytest.mark.parametrize("n", [1, 20])
def test_form_list_query_count(n, nurse, api_client, django_assert_num_queries):
    _build_forms(n)
    client = api_client(nurse)
    with django_assert_num_queries(EXPECTED_QUERIES[("form_list", n)]):
        assert client.get("/api/survey/form/").status_code == 200


@pytest.mark.parametrize("n", [1, 20])
def test_form_retrieve_query_count(n, nurse, api_client, django_assert_num_queries):
    form = FormFactory(name="Grande")
    _add_questions(form, n)
    client = api_client(nurse)
    with django_assert_num_queries(EXPECTED_QUERIES[("form_retrieve", n)]):
        assert client.get(f"/api/survey/form/{form.id}/").status_code == 200


@pytest.mark.parametrize("n", [1, 20])
def test_form_response_list_query_count(n, anemia, nurse, app_admin, api_client, django_assert_num_queries):
    for i in range(n):
        make_anemia_response(anemia, nurse, dni=f"7000{i:04d}", notes=f"obs {i}", weight="9", height="70")
    client = api_client(app_admin)
    with django_assert_num_queries(EXPECTED_QUERIES[("form_response_list", n)]):
        resp = client.get("/api/survey/form-response/")
    assert resp.status_code == 200
    assert len(resp.json()) == n
