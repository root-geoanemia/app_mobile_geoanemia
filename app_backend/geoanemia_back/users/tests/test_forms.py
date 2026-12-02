"""Tests de los formularios de admin del modelo User REAL.

Login por email, ``username`` = DNI (opcional), ``user_type`` obligatorio,
enfermeras con numero de licencia. (Los tests de cookiecutter apuntaban a
``UserAdminCreationForm``, que ya no existe.)
"""

import pytest

from geoanemia_back.users.forms import UserChangeForm
from geoanemia_back.users.forms import UserCreationForm
from geoanemia_back.users.models import User
from geoanemia_back.users.tests.factories import AdminFactory
from geoanemia_back.users.tests.factories import NurseFactory
from geoanemia_back.users.tests.factories import UserFactory

pytestmark = pytest.mark.django_db

PASSWORD = "My_R@ndom-P@ssw0rd"  # noqa: S105


def _data(**overrides):
    data = {
        "user_type": User.UserType.PATIENT,
        "email": "nuevo@geoanemia.test",
        "username": "44444444",
        "first_name": "Nuevo",
        "last_name": "Usuario",
        "password1": PASSWORD,
        "password2": PASSWORD,
    }
    data.update(overrides)
    return data


class TestUserCreationForm:
    def test_valid_patient_is_created(self):
        form = UserCreationForm(_data())
        assert form.is_valid(), form.errors
        user = form.save()
        assert user.user_type == User.UserType.PATIENT
        assert user.username == "44444444"
        assert user.check_password(PASSWORD)

    def test_patient_without_email_nor_dni_is_valid(self):
        form = UserCreationForm(_data(email="", username=""))
        assert form.is_valid(), form.errors
        assert form.save().username is None  # username en blanco se guarda como NULL

    @pytest.mark.xfail(
        strict=True,
        reason=(
            "BUG-9: AbstractUser.clean() normaliza email=None a '' y el unique de email "
            "impide crear un SEGUNDO usuario sin correo desde el admin"
        ),
    )
    def test_two_patients_without_email_can_be_created(self):
        first = UserCreationForm(_data(email="", username=""))
        assert first.is_valid(), first.errors
        first.save()
        second = UserCreationForm(_data(email="", username=""))
        assert second.is_valid(), second.errors

    def test_duplicate_email_error_message(self, user: User):
        form = UserCreationForm(_data(email=user.email))
        assert not form.is_valid()
        assert list(form.errors) == ["email"]
        assert form.errors["email"] == ["Este correo electrónico ya está registrado."]

    def test_duplicate_username_error_message(self, user: User):
        form = UserCreationForm(_data(username=user.username))
        assert not form.is_valid()
        assert form.errors["username"] == ["Ya existe un usuario con este nombre de usuario."]

    @pytest.mark.parametrize("user_type", [User.UserType.NURSE, User.UserType.ADMIN])
    def test_email_required_for_staff_types(self, user_type):
        form = UserCreationForm(_data(user_type=user_type, email="", license_number_text="CEP-1"))
        assert not form.is_valid()
        assert form.errors["email"] == ["El correo es obligatorio para Administradores y Enfermeras."]

    def test_nurse_requires_license_number(self):
        form = UserCreationForm(_data(user_type=User.UserType.NURSE))
        assert not form.is_valid()
        assert form.errors["license_number_text"] == ["El número de licencia es obligatorio para los enfermeros(as)."]

    def test_nurse_with_license_is_valid(self):
        form = UserCreationForm(_data(user_type=User.UserType.NURSE, license_number_text="CEP-77"))
        assert form.is_valid(), form.errors
        assert form.save().license_number_text == "CEP-77"

    def test_user_type_is_required(self):
        data = _data()
        del data["user_type"]
        form = UserCreationForm(data)
        # el modelo tiene default PATIENT, pero el campo del form sigue siendo obligatorio
        assert not form.is_valid()
        assert "user_type" in form.errors

    def test_password_mismatch(self):
        form = UserCreationForm(_data(password2="otra-clave-123"))
        assert not form.is_valid()
        assert "password2" in form.errors


class TestUserChangeForm:
    def test_meta_model_and_fields(self):
        assert UserChangeForm.Meta.model is User

    def test_edit_existing_user_keeps_identity(self):
        nurse = NurseFactory(email="n@geoanemia.test", username="11112222")
        form = UserChangeForm(
            instance=nurse,
            data={
                "username": "11112222", "email": "n@geoanemia.test", "first_name": "Nueva",
                "last_name": "Nombre", "user_type": "NURSE", "document_type": "DNI",
                "date_joined": nurse.date_joined, "is_active": True, "password": nurse.password,
                "order": 1,
            },
        )  # fmt: skip
        assert form.is_valid(), form.errors
        assert form.save().first_name == "Nueva"


def test_factories_build_consistent_users():
    admin = AdminFactory()
    assert admin.is_admin and not admin.is_nurse and not admin.is_patient
    assert UserFactory().is_patient
