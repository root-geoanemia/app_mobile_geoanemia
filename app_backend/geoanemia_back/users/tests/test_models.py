import datetime

import pytest

from geoanemia_back.users.models import User
from geoanemia_back.users.tests.factories import AdminFactory
from geoanemia_back.users.tests.factories import NurseFactory
from geoanemia_back.users.tests.factories import PatientFactory
from geoanemia_back.users.tests.factories import SuperuserFactory
from geoanemia_back.users.tests.factories import UserFactory


def test_user_get_absolute_url(user: User):
    assert user.get_absolute_url() == f"/users/{user.pk}/"


@pytest.mark.django_db
class TestUserModel:
    def test_login_field_is_email_and_username_is_the_dni(self):
        assert User.USERNAME_FIELD == "email"
        assert User.REQUIRED_FIELDS == ["username", "first_name", "last_name"]

    def test_default_user_type_is_patient(self):
        assert User.objects.create(email="a@b.com").user_type == User.UserType.PATIENT

    @pytest.mark.parametrize(
        ("factory", "flags"),
        [
            (NurseFactory, (True, False, False)),
            (AdminFactory, (False, True, False)),
            (PatientFactory, (False, False, True)),
        ],
    )
    def test_role_helpers(self, factory, flags):
        u = factory()
        assert (u.is_nurse, u.is_admin, u.is_patient) == flags

    def test_superuser_is_not_is_admin_by_user_type(self):
        """is_admin mira solo ``user_type``; los superusers pasan por ``is_superuser``."""
        root = SuperuserFactory()
        assert root.is_superuser and not root.is_admin

    def test_patient_identifier_is_generated_from_initials_dni_and_birthdate(self):
        p = UserFactory(
            username="70099798", first_name="Juan Carlos", last_name="Pérez López",
            birthdate=datetime.date(1995, 10, 10),
        )  # fmt: skip
        assert p.patient_identifier == "JCPL-70099798-19951010"

    def test_patient_identifier_not_generated_without_birthdate(self):
        assert UserFactory(birthdate=None).patient_identifier is None

    def test_patient_identifier_is_generated_when_birthdate_is_a_string(self):
        u = User(username="1", first_name="A", last_name="B", birthdate="1990-01-02")
        u.generate_patient_identifier()
        assert u.patient_identifier == "AB-1-19900102"

    def test_patient_identifier_recomputed_on_save_for_patients_only(self):
        p = PatientFactory(username="12121212", first_name="Ana", last_name="Gomez")
        assert p.patient_identifier == "AG-12121212-20240110"
        p.first_name = "Beatriz"
        p.save()  # pre_save signal regenera para PATIENT
        assert p.patient_identifier == "BG-12121212-20240110"
        nurse = NurseFactory(username="13131313", birthdate=datetime.date(1990, 1, 1), first_name="Ana", last_name="Gomez")
        first = nurse.patient_identifier
        nurse.first_name = "Zoe"
        nurse.save()
        assert nurse.patient_identifier == first  # no se regenera fuera de PATIENT

    def test_get_full_name_is_last_name_first_with_email_fallback(self):
        u = User(email="x@y.com", first_name="Juan", last_name="Perez")
        assert u.get_full_name() == "Perez, Juan"
        assert User(email="x@y.com").get_full_name() == "x@y.com"
        assert User(email="x@y.com", first_name="Solo").get_full_name() == "Solo"

    def test_str_shows_full_name_and_dni(self):
        assert str(User(username="123", first_name="Juan", last_name="Perez")) == "Perez, Juan (123)"

    def test_email_and_dni_are_unique(self):
        from django.db import IntegrityError, transaction

        UserFactory(email="dup@geoanemia.test", username="30303030")
        with pytest.raises(IntegrityError), transaction.atomic():
            User.objects.create(email="dup@geoanemia.test", username="30303031")
        with pytest.raises(IntegrityError), transaction.atomic():
            User.objects.create(email="otro@geoanemia.test", username="30303030")
