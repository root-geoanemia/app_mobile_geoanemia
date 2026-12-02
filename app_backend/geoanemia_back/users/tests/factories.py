"""Factories de usuarios que reflejan el modelo REAL.

- Login por email; ``username`` guarda el DNI.
- ``user_type`` in {NURSE, PATIENT, ADMIN, GUEST}.
- ``patient_identifier`` se autogenera (iniciales + DNI + fecha de nacimiento).
"""

import datetime
from collections.abc import Sequence
from typing import Any

import factory
from factory import post_generation
from factory.django import DjangoModelFactory

from geoanemia_back.users.models import User

DEFAULT_PASSWORD = "Passw0rd-Test!"  # noqa: S105


class UserFactory(DjangoModelFactory[User]):
    email = factory.Sequence(lambda n: f"user{n}@geoanemia.test")
    # DNI de 8 digitos, unico por secuencia.
    username = factory.Sequence(lambda n: f"{20000000 + n:08d}")
    first_name = "Nombre"
    last_name = "Apellido"
    user_type = User.UserType.PATIENT

    @post_generation
    def password(self, create: bool, extracted: Sequence[Any], **kwargs):  # noqa: FBT001
        self.set_password(extracted or DEFAULT_PASSWORD)

    @classmethod
    def _after_postgeneration(cls, instance, create, results=None):
        if create and results and not cls._meta.skip_postgeneration_save:
            instance.save()

    class Meta:
        model = User
        django_get_or_create = ["email"]


class NurseFactory(UserFactory):
    user_type = User.UserType.NURSE
    license_number_text = factory.Sequence(lambda n: f"CEP-{1000 + n}")


class AdminFactory(UserFactory):
    user_type = User.UserType.ADMIN


class SuperuserFactory(UserFactory):
    """Como ``createsuperuser``: is_superuser/is_staff, user_type por defecto."""

    is_staff = True
    is_superuser = True


class PatientFactory(UserFactory):
    """Paciente sin correo (lo habitual: se crea desde las respuestas)."""

    user_type = User.UserType.PATIENT
    birthdate = datetime.date(2024, 1, 10)
    email = None

    class Meta:
        model = User
        # sin email no se puede usar get_or_create por email
        django_get_or_create = ["username"]
