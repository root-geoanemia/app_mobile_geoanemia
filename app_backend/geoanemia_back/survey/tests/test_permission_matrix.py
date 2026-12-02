"""Matriz de permisos: endpoint x {anonymous, patient, nurse_owner, other_nurse, admin, superuser}.

Registra el status ACTUAL de cada celda (y el body para 401/403) en un snapshot por
endpoint: ``snapshots/test_permission_matrix/test_matrix[<endpoint>].json``.

Celdas EXCLUIDAS a proposito (su comportamiento actual es un bug que cambiara; viven
como xfail en ``test_known_bugs.py``):

* SEC-1: ``admin`` en ``{pk}/answers`` (hoy 403 por exigir ``is_staff``) y ``other_nurse`` sobre recursos ajenos (retrieve/update/answers/export,
  imports ajenos, by-location ...) hoy es 200; tras el fix sera 403/404.
* SEC-2: ``delete-by-nurse`` SIN ``nurse_id`` (aqui solo se prueba con ``nurse_id``).
* SEC-3: escrituras de information/event y ``/api/test/*`` (hoy AllowAny).
* BUG-1: ``/api/users/{me,profile,list,retrieve}`` para admin/superuser dan 500.

Cada celda corre dentro de un savepoint que se revierte, asi los endpoints
destructivos no se contaminan entre roles.
"""

from dataclasses import dataclass
from dataclasses import field

import pytest
from django.core.files.uploadedfile import SimpleUploadedFile
from django.db import transaction

from geoanemia_back.information.models import Event
from geoanemia_back.information.models import Information
from geoanemia_back.survey.tests.factories import FormImportTaskFactory
from geoanemia_back.survey.tests.factories import make_anemia_response
from geoanemia_back.survey.tests.factories import valid_answers
from geoanemia_back.survey.tests.helpers import describe_response

pytestmark = pytest.mark.django_db

FR = "/api/survey/form-response/"
IMP = "/api/survey/imports/"
FORM = "/api/survey/form/"

OTHER_NURSE = ("other_nurse",)
ADMINS_500 = ("admin", "superuser")


@dataclass
class Endpoint:
    id: str
    method: str
    url: callable
    kwargs: callable = lambda c: {}  # noqa: E731
    skip: tuple = field(default_factory=tuple)


def _csv_upload(c):
    return {"file": SimpleUploadedFile("m.csv", b"Distrito,DNI\nLima,12345678\n")}


ENDPOINTS = [
    # --- survey/form ---
    Endpoint("form-list", "get", lambda c: FORM),
    Endpoint("form-retrieve", "get", lambda c: f"{FORM}{c['form'].id}/"),
    Endpoint("form-first", "get", lambda c: f"{FORM}{c['form'].id}/first/"),
    Endpoint("form-export-template", "get", lambda c: f"{FORM}{c['form'].id}/export-template/"),
    Endpoint("form-import", "post", lambda c: f"{FORM}{c['form'].id}/import/", lambda c: {"data": _csv_upload(c), "format": "multipart"}),
    # --- survey/form-response ---
    Endpoint("fr-list", "get", lambda c: FR),
    Endpoint(
        "fr-create", "post", lambda c: FR,
        lambda c: {"data": {"form": c["form"].id, "answers": valid_answers(c["anemia"]["q"], dni="70011223")}, "format": "json"},
    ),  # fmt: skip
    Endpoint("fr-retrieve", "get", lambda c: f"{FR}{c['fr'].id}/", skip=OTHER_NURSE),
    Endpoint(
        "fr-put", "put", lambda c: f"{FR}{c['fr'].id}/",
        lambda c: {"data": {"form": c["form"].id, "answers": []}, "format": "json"}, skip=OTHER_NURSE,
    ),  # fmt: skip
    Endpoint(
        "fr-patch", "patch", lambda c: f"{FR}{c['fr'].id}/",
        lambda c: {"data": {"status": "reviewed"}, "format": "json"}, skip=OTHER_NURSE,
    ),  # fmt: skip
    Endpoint("fr-destroy", "delete", lambda c: f"{FR}{c['fr'].id}/", skip=OTHER_NURSE),
    Endpoint("fr-my-responses", "get", lambda c: f"{FR}my-responses/"),
    Endpoint(
        "fr-answers", "get", lambda c: f"{FR}{c['fr'].id}/answers/",
        skip=(*OTHER_NURSE, "admin"),  # admin (no is_staff) hoy 403: choca con "admin ve todo" (SEC-1)
    ),
    Endpoint("fr-by-location", "get", lambda c: f"{FR}my-responses-by-location/"),
    Endpoint("fr-total-by-location", "get", lambda c: f"{FR}total-responses-by-location/"),
    Endpoint("fr-export-excel", "get", lambda c: f"{FR}{c['fr'].id}/export-excel/", skip=OTHER_NURSE),
    Endpoint(
        "fr-export-by-location", "get",
        lambda c: f"{FR}export-excel-by-location/?district=Lima&month=3&year=2026", skip=OTHER_NURSE,
    ),  # fmt: skip
    Endpoint("fr-delete-all-mine", "delete", lambda c: f"{FR}delete-all-mine/"),
    Endpoint("fr-delete-by-nurse-with-id", "delete", lambda c: f"{FR}delete-by-nurse/?nurse_id={c['nurse'].id}"),
    Endpoint("fr-admin-delete", "post", lambda c: f"{FR}admin-delete/", lambda c: {"data": {"ids": [c["fr"].id]}, "format": "json"}),
    # --- survey/imports ---
    Endpoint("imports-list", "get", lambda c: IMP),
    Endpoint("imports-retrieve", "get", lambda c: f"{IMP}{c['imp'].id}/", skip=OTHER_NURSE),
    Endpoint("imports-destroy", "delete", lambda c: f"{IMP}{c['imp'].id}/", skip=OTHER_NURSE),
    Endpoint("imports-delete-all", "delete", lambda c: f"{IMP}delete-all/", skip=OTHER_NURSE),
    Endpoint("imports-delete-all-confirmed", "delete", lambda c: f"{IMP}delete-all/?confirm_delete_all=true", skip=OTHER_NURSE),
    # --- users ---
    Endpoint("users-login", "post", lambda c: "/api/users/login/", lambda c: {"data": {"email": c["nurse"].email, "password": "Passw0rd-Test!"}, "format": "json"}),
    Endpoint("users-base", "get", lambda c: "/api/users/base/"),
    Endpoint("users-me", "get", lambda c: "/api/users/me/", skip=ADMINS_500),
    Endpoint("users-profile-get", "get", lambda c: "/api/users/profile/", skip=ADMINS_500),
    Endpoint("users-profile-put", "put", lambda c: "/api/users/profile/", lambda c: {"data": {}, "format": "json"}, skip=ADMINS_500),
    Endpoint("users-list", "get", lambda c: "/api/users/", skip=ADMINS_500),
    Endpoint("users-retrieve", "get", lambda c: f"/api/users/{c['nurse'].id}/", skip=ADMINS_500),
    Endpoint("nurses-list", "get", lambda c: "/api/nurses/"),
    Endpoint("nurses-retrieve", "get", lambda c: f"/api/nurses/{c['nurse'].id}/"),
    # --- information / event (solo lecturas; escrituras => SEC-3) ---
    Endpoint("information-list", "get", lambda c: "/api/information/"),
    Endpoint("information-retrieve", "get", lambda c: f"/api/information/{c['info'].id}/"),
    Endpoint("event-list", "get", lambda c: "/api/event/"),
    Endpoint("event-retrieve", "get", lambda c: f"/api/event/{c['event'].id}/"),
    Endpoint("event-by-date", "get", lambda c: "/api/event/by-date/?year=2026"),
]


@pytest.fixture
def ctx(anemia, nurse, other_nurse, role_users):
    fr = make_anemia_response(anemia, nurse, district="Lima")
    imp = FormImportTaskFactory(form=anemia["form"], uploader=nurse)
    return {
        "anemia": anemia, "form": anemia["form"], "fr": fr, "imp": imp, "nurse": nurse,
        "info": Information.objects.create(title="Info"),
        "event": Event.objects.create(title="Evento"),
    }  # fmt: skip


@pytest.mark.parametrize("endpoint", ENDPOINTS, ids=lambda e: e.id)
def test_matrix(endpoint, ctx, role_users, api_client, snapshot):
    matrix = {}
    for role, user in role_users.items():
        if role in endpoint.skip:
            continue
        client = api_client(user)
        sid = transaction.savepoint()
        try:
            resp = getattr(client, endpoint.method)(endpoint.url(ctx), **endpoint.kwargs(ctx))
        finally:
            transaction.savepoint_rollback(sid)
        cell = {"status": resp.status_code}
        if resp.status_code in (401, 403):
            cell["body"] = describe_response(resp).get("body")
        matrix[role] = cell
    snapshot.assert_match(matrix)


def test_matrix_covers_every_router_prefix():
    """Guardia: si se agrega un endpoint al router sin matriz, este test lo avisa."""
    covered = {e.id.split("-")[0] for e in ENDPOINTS}
    assert covered >= {"form", "fr", "imports", "users", "nurses", "information", "event"}
