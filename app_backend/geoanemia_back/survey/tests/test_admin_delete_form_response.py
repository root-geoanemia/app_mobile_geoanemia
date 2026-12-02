"""
Tests del endpoint admin-only para eliminar FormResponse por id(s).

Endpoint: POST /api/survey/form-response/admin-delete/
Reglas que verificamos:
  - Solo administradores pueden ejecutarlo (enfermera -> 403).
  - Borra el/los FormResponse y sus Answers (cascada).
  - NO toca el Form ni sus Question/QuestionOption.
  - Acepta uno o varios ids; reporta los ids no encontrados.
  - Valida la entrada (sin ids -> 400; ningún id existe -> 404).
"""

import pytest
from rest_framework import status
from rest_framework.test import APIClient
from rest_framework_simplejwt.tokens import RefreshToken

from geoanemia_back.survey.models import Answer
from geoanemia_back.survey.models import Form
from geoanemia_back.survey.models import FormResponse
from geoanemia_back.survey.models import Question
from geoanemia_back.users.models import User

URL = "/api/survey/form-response/admin-delete/"


def _auth_client(user: User) -> APIClient:
    """Cliente DRF autenticado con un JWT real del usuario (lo exige IsAdmin)."""
    client = APIClient()
    token = RefreshToken.for_user(user).access_token
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {token}")
    return client


@pytest.fixture
def admin_user(db) -> User:
    return User.objects.create(
        email="admin@geoanemia.test",
        username="10000001",
        user_type=User.UserType.ADMIN,
    )


@pytest.fixture
def nurse_user(db) -> User:
    return User.objects.create(
        email="nurse@geoanemia.test",
        username="10000002",
        user_type=User.UserType.NURSE,
    )


@pytest.fixture
def form_with_response(db, nurse_user: User):
    """Un Form con 1 pregunta, 1 FormResponse y 1 Answer asociada."""
    form = Form.objects.create(name="Tamizaje Anemia", is_active=True)
    question = Question.objects.create(
        form=form,
        question_text="Nivel de hemoglobina",
        type_question="number",
    )
    response = FormResponse.objects.create(form=form, user=nurse_user)
    answer = Answer.objects.create(
        form_response=response,
        question=question,
        value="11.5",
    )
    return {
        "form": form,
        "question": question,
        "response": response,
        "answer": answer,
    }


@pytest.mark.django_db
def test_admin_borra_una_respuesta_y_conserva_el_form(form_with_response, admin_user):
    data = form_with_response
    client = _auth_client(admin_user)

    res = client.post(URL, {"id": data["response"].id}, format="json")

    assert res.status_code == status.HTTP_200_OK
    assert res.data["deleted_form_responses"] == [data["response"].id]

    # El FormResponse y su Answer se borraron…
    assert not FormResponse.objects.filter(id=data["response"].id).exists()
    assert not Answer.objects.filter(id=data["answer"].id).exists()
    # …pero el Form y su pregunta siguen INTACTOS.
    assert Form.objects.filter(id=data["form"].id).exists()
    assert Question.objects.filter(id=data["question"].id).exists()


@pytest.mark.django_db
def test_admin_borra_varios_y_reporta_no_encontrados(admin_user, nurse_user):
    form = Form.objects.create(name="F", is_active=True)
    r1 = FormResponse.objects.create(form=form, user=nurse_user)
    r2 = FormResponse.objects.create(form=form, user=nurse_user)
    inexistente = 999_999

    client = _auth_client(admin_user)
    res = client.post(URL, {"ids": [r1.id, r2.id, inexistente]}, format="json")

    assert res.status_code == status.HTTP_200_OK
    assert set(res.data["deleted_form_responses"]) == {r1.id, r2.id}
    assert res.data["not_found"] == [inexistente]
    assert not FormResponse.objects.filter(id__in=[r1.id, r2.id]).exists()
    # El form sigue ahí.
    assert Form.objects.filter(id=form.id).exists()


@pytest.mark.django_db
def test_enfermera_no_puede_borrar_403(form_with_response, nurse_user):
    data = form_with_response
    client = _auth_client(nurse_user)

    res = client.post(URL, {"id": data["response"].id}, format="json")

    assert res.status_code == status.HTTP_403_FORBIDDEN
    # No se borró nada.
    assert FormResponse.objects.filter(id=data["response"].id).exists()


@pytest.mark.django_db
def test_sin_ids_devuelve_400(admin_user):
    client = _auth_client(admin_user)
    res = client.post(URL, {}, format="json")
    assert res.status_code == status.HTTP_400_BAD_REQUEST


@pytest.mark.django_db
def test_ids_no_enteros_devuelve_400(admin_user):
    client = _auth_client(admin_user)
    res = client.post(URL, {"ids": ["abc"]}, format="json")
    assert res.status_code == status.HTTP_400_BAD_REQUEST


@pytest.mark.django_db
def test_ningun_id_existe_devuelve_404(admin_user):
    client = _auth_client(admin_user)
    res = client.post(URL, {"ids": [888_888, 999_999]}, format="json")
    assert res.status_code == status.HTTP_404_NOT_FOUND
