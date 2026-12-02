from io import StringIO

import pytest
from django.core.management import call_command

from geoanemia_back.users.models import User


@pytest.mark.django_db
class TestUserManager:
    def test_create_user(self):
        user = User.objects.create_user(
            email="john@example.com",
            password="something-r@nd0m!",  # noqa: S106
        )
        assert user.email == "john@example.com"
        assert not user.is_staff
        assert not user.is_superuser
        assert user.check_password("something-r@nd0m!")
        assert user.username is None

    def test_create_superuser(self):
        user = User.objects.create_superuser(
            email="admin@example.com",
            password="something-r@nd0m!",  # noqa: S106
        )
        assert user.email == "admin@example.com"
        assert user.is_staff
        assert user.is_superuser
        assert user.username is None

    def test_create_superuser_username_ignored(self):
        user = User.objects.create_superuser(
            email="test@example.com",
            password="something-r@nd0m!",  # noqa: S106
        )
        assert user.username is None


@pytest.mark.django_db
def test_createsuperuser_command():
    """Ensure createsuperuser command works with our custom manager."""
    out = StringIO()
    # REQUIRED_FIELDS = username (DNI), first_name, last_name
    command_result = call_command(
        "createsuperuser",
        "--email", "henry@example.com",
        "--username", "99999999",
        "--first_name", "Henry",
        "--last_name", "Root",
        interactive=False,
        stdout=out,
    )  # fmt: skip

    assert command_result is None
    assert out.getvalue() == "Superuser created successfully.\n"
    user = User.objects.get(email="henry@example.com")
    assert not user.has_usable_password()
    assert user.is_superuser
    # createsuperuser NO fija user_type: queda PATIENT (default); IsAdmin igual lo deja
    # pasar porque IsRole acepta is_superuser.
    assert user.user_type == User.UserType.PATIENT
    assert not user.is_admin
