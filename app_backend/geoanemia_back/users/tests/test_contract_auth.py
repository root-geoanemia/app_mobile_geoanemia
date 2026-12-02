"""Contrato de autenticacion y de /api/users/ + /api/nurses/.

Los endpoints rotos hoy (``name`` inexistente en el modelo User => 500) estan
como xfail estricto con el comportamiento deseado; al arreglarlos el xfail
"flipea" y hay que retirar el marcador.
"""

import datetime as dt

import pytest
from rest_framework_simplejwt.tokens import AccessToken
from rest_framework_simplejwt.tokens import RefreshToken

from geoanemia_back.users.models import User
from geoanemia_back.users.tests.factories import DEFAULT_PASSWORD
from geoanemia_back.users.tests.factories import NurseFactory
from geoanemia_back.users.tests.factories import PatientFactory

pytestmark = pytest.mark.django_db

LOGIN = "/api/users/login/"
PROTECTED = "/api/survey/form/"  # IsNurseOrAdmin


# ------------------------------- login ------------------------------------


def _login(client, email, password=DEFAULT_PASSWORD):
    return client.post(LOGIN, {"email": email, "password": password}, format="json")


@pytest.mark.parametrize("who", ["nurse", "app_admin", "superuser", "patient_with_email"])
def test_login_ok_returns_tokens_and_user_type(who, request, api_client, snapshot):
    if who == "patient_with_email":
        user = PatientFactory(username="66666666", email="paciente@geoanemia.test")
    else:
        user = request.getfixturevalue(who)
    resp = _login(api_client(), user.email)
    snapshot.response(resp)
    assert set(resp.json()) == {"refresh", "access", "user_type"}


def test_login_access_token_claims(nurse, api_client, snapshot):
    body = _login(api_client(), nurse.email).json()
    access = AccessToken(body["access"]).payload
    refresh = RefreshToken(body["refresh"]).payload
    strip = {"jti"}
    snapshot.assert_match(
        {
            "access": {k: v for k, v in access.items() if k not in strip},
            "refresh": {k: v for k, v in refresh.items() if k not in strip},
            "access_lifetime_hours": (access["exp"] - access["iat"]) / 3600,
        }
    )


def test_login_does_not_update_last_login(nurse, api_client):
    """El login custom no usa ``update_last_login``."""
    _login(api_client(), nurse.email)
    nurse.refresh_from_db()
    assert nurse.last_login is None


def test_login_token_authenticates_protected_endpoint(nurse, api_client):
    body = _login(api_client(), nurse.email).json()
    client = api_client()
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {body['access']}")
    assert client.get(PROTECTED).status_code == 200


def test_login_wrong_password(nurse, api_client, snapshot):
    snapshot.response(_login(api_client(), nurse.email, "incorrecta"))


def test_login_unknown_email_same_message_as_wrong_password(nurse, api_client, snapshot):
    resp = _login(api_client(), "nadie@geoanemia.test")
    snapshot.response(resp)
    assert resp.json() == _login(api_client(), nurse.email, "x").json()


def test_login_is_by_email_not_by_username_dni(nurse, api_client, snapshot):
    snapshot.response(api_client().post(LOGIN, {"email": nurse.username, "password": DEFAULT_PASSWORD}, format="json"))


def test_login_email_lookup_is_case_sensitive(nurse, api_client):
    resp = _login(api_client(), nurse.email.upper())
    assert resp.status_code == 400


@pytest.mark.parametrize(
    "payload",
    [{}, {"email": "a@b.com"}, {"password": "x"}, {"email": "no-es-email", "password": "x"}],
    ids=["empty", "no_password", "no_email", "bad_email"],
)
def test_login_validation_errors(payload, api_client, snapshot):
    snapshot.response(api_client().post(LOGIN, payload, format="json"))


def test_login_patient_without_usable_password_cannot_login(nurse, api_client):
    p = PatientFactory(username="66666667", email="p2@geoanemia.test")
    p.password = ""
    p.save()
    assert _login(api_client(), "p2@geoanemia.test", "").status_code == 400


def test_login_get_not_allowed(api_client, snapshot):
    snapshot.response(api_client().get(LOGIN))


# ------------------------- how tokens are accepted ------------------------


def _with_header(api_client, value):
    client = api_client()
    client.credentials(HTTP_AUTHORIZATION=value)
    return client.get(PROTECTED)


def test_missing_credentials(api_client, snapshot):
    snapshot.response(api_client().get(PROTECTED))


def test_garbage_token_is_403(api_client, snapshot):
    snapshot.response(_with_header(api_client, "Bearer no-es-un-jwt"))


def test_refresh_token_is_not_accepted_as_access(nurse, api_client):
    refresh = str(RefreshToken.for_user(nurse))
    assert _with_header(api_client, f"Bearer {refresh}").status_code == 403


def test_expired_token_is_403(nurse, api_client, frozen_time):
    token = str(RefreshToken.for_user(nurse).access_token)
    frozen_time.tick(dt.timedelta(hours=24, seconds=1))
    assert _with_header(api_client, f"Bearer {token}").status_code == 403


def test_token_valid_just_before_24h(nurse, api_client, frozen_time):
    token = str(RefreshToken.for_user(nurse).access_token)
    frozen_time.tick(dt.timedelta(hours=23, minutes=59))
    assert _with_header(api_client, f"Bearer {token}").status_code == 200


def test_token_of_deleted_user_is_403(nurse, api_client):
    token = str(RefreshToken.for_user(nurse).access_token)
    nurse.delete()
    assert _with_header(api_client, f"Bearer {token}").status_code == 403


def test_auth_scheme_word_is_ignored_by_custom_permission(nurse, api_client):
    """``JWTPermission`` toma el 2do token del header sin verificar el esquema."""
    token = str(RefreshToken.for_user(nurse).access_token)
    assert _with_header(api_client, f"Cualquiera {token}").status_code == 200


# ------------------------------- base -------------------------------------


def test_base_is_public(anemia, api_client, snapshot):
    snapshot.response(api_client().get("/api/users/base/"))


def test_base_without_forms_has_empty_general(db, api_client):
    assert api_client().get("/api/users/base/").json()["general"] == {}


# ------------------------------- nurses -----------------------------------


def test_nurses_list_as_admin(nurse, other_nurse, patient_user, app_admin, api_client, snapshot):
    NurseFactory(email="inactiva@geoanemia.test", username="10000004", last_name="Zeta", is_active=False)
    NurseFactory(email="aaa@geoanemia.test", username="10000005", first_name="Zoe", last_name="Alfa")
    resp = api_client(app_admin).get("/api/nurses/")
    snapshot.response(resp)
    # sin paginacion, orden apellido-nombre, solo NURSE activas
    assert isinstance(resp.json(), list)
    assert [u["username"] for u in resp.json()] == ["10000005", "10000002", "10000003"]


def test_nurses_retrieve_as_admin(nurse, app_admin, api_client, snapshot):
    snapshot.response(api_client(app_admin).get(f"/api/nurses/{nurse.id}/"))


def test_nurses_retrieve_non_nurse_is_404(patient_user, app_admin, api_client, snapshot):
    snapshot.response(api_client(app_admin).get(f"/api/nurses/{patient_user.id}/"))


def test_nurses_is_read_only(nurse, app_admin, api_client, snapshot):
    client = api_client(app_admin)
    snapshot.assert_match(
        {
            "post": client.post("/api/nurses/", {}, format="json").status_code,
            "delete": client.delete(f"/api/nurses/{nurse.id}/").status_code,
        }
    )
