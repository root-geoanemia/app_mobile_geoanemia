"""Contrato de /api/information/, /api/event/ y /api/test/*.

Las escrituras se hacen como ADMIN (sigue funcionando cuando SEC-3 exija admin);
las lecturas son publicas hoy y deben seguir siendolo. Los endpoints /api/test/*
(destructivos) se cubren solo por status; ver SEC-3 en
``survey/tests/test_known_bugs.py``.
"""

import datetime as dt

import pytest
from django.core.files.uploadedfile import SimpleUploadedFile

from geoanemia_back.information.models import Event
from geoanemia_back.information.models import Information

pytestmark = pytest.mark.django_db

UTC = dt.timezone.utc


@pytest.fixture
def infos(deterministic_ids):
    return [
        Information.objects.create(title="Que es la anemia", description="Definicion", url="https://oms.org/a"),
        Information.objects.create(title="Hierro", description="Alimentos ricos en hierro", content="Contenido"),
    ]


@pytest.fixture
def events(deterministic_ids):
    return [
        Event.objects.create(
            title="Taller de nutricion", description="Sala 1", location="Lima",
            start_datetime=dt.datetime(2026, 3, 10, 9, 0, tzinfo=UTC),
            end_datetime=dt.datetime(2026, 3, 10, 11, 0, tzinfo=UTC),
        ),
        Event.objects.create(
            title="Campana de tamizaje", start_datetime=dt.datetime(2026, 3, 31, 23, 30, tzinfo=UTC),
        ),
        Event.objects.create(title="Abril", start_datetime=dt.datetime(2026, 4, 1, 0, 0, tzinfo=UTC)),
        Event.objects.create(title="Otro anio", start_datetime=dt.datetime(2027, 1, 1, 0, 0, tzinfo=UTC)),
        Event.objects.create(title="Sin fecha"),
    ]


# ------------------------------ information ------------------------------


def test_information_list_is_public(infos, api_client, snapshot):
    snapshot.response(api_client().get("/api/information/"))


def test_information_retrieve_is_public(infos, api_client, snapshot):
    snapshot.response(api_client().get(f"/api/information/{infos[0].id}/"))


def test_information_retrieve_404(infos, api_client, snapshot):
    snapshot.response(api_client().get("/api/information/99999/"))


@pytest.mark.parametrize("term", ["anemia", "hierro", "oms", "nada-coincide"])
def test_information_search(term, infos, api_client):
    titles = [i["title"] for i in api_client().get(f"/api/information/?search={term}").json()]
    expected = {
        "anemia": ["Que es la anemia"], "hierro": ["Hierro"], "oms": ["Que es la anemia"], "nada-coincide": [],
    }[term]  # fmt: skip
    assert sorted(titles) == sorted(expected)


def test_information_crud_as_admin(deterministic_ids, app_admin, api_client, snapshot):
    client = api_client(app_admin)
    created = client.post("/api/information/", {"title": "Nueva", "description": "d", "url": "https://x.org"}, format="json")
    iid = created.json()["id"]
    put = client.put(f"/api/information/{iid}/", {"title": "Nueva v2", "description": "d2"}, format="json")
    patch = client.patch(f"/api/information/{iid}/", {"content": "cuerpo"}, format="json")
    got = client.get(f"/api/information/{iid}/")
    deleted = client.delete(f"/api/information/{iid}/")
    gone = client.get(f"/api/information/{iid}/")
    snapshot.assert_match(
        {
            "post": [created.status_code, created.json()],
            "put": [put.status_code, put.json()],
            "patch": [patch.status_code, patch.json()],
            "get": [got.status_code, got.json()],
            "delete": [deleted.status_code, deleted.content.decode()],
            "get_after_delete": gone.status_code,
        }
    )


def test_information_create_with_file_upload(deterministic_ids, app_admin, api_client, snapshot):
    resp = api_client(app_admin).post(
        "/api/information/",
        {"title": "Con archivo", "file": SimpleUploadedFile("guia.pdf", b"%PDF-1.4 x", content_type="application/pdf")},
        format="multipart",
    )
    snapshot.response(resp)


def test_information_create_validation_error(deterministic_ids, app_admin, api_client, snapshot):
    snapshot.response(api_client(app_admin).post("/api/information/", {"title": "x" * 300, "url": "no-url"}, format="json"))


# -------------------------------- events ---------------------------------


def test_event_list_is_public(events, api_client, snapshot):
    snapshot.response(api_client().get("/api/event/"))


def test_event_retrieve(events, api_client, snapshot):
    snapshot.response(api_client().get(f"/api/event/{events[0].id}/"))


def test_event_search(events, api_client):
    assert [e["title"] for e in api_client().get("/api/event/?search=nutricion").json()] == ["Taller de nutricion"]
    # busqueda por fecha exacta (YYYY-MM-DD) sobre los campos de fecha
    found = api_client().get("/api/event/?search=2026-03-10").json()
    assert [e["title"] for e in found] == ["Taller de nutricion"]


def test_event_crud_as_admin(deterministic_ids, app_admin, api_client, snapshot):
    client = api_client(app_admin)
    body = {"title": "Evento", "location": "Cusco", "start_datetime": "2026-05-01T10:00:00Z", "end_datetime": "2026-05-01T12:00:00Z"}
    created = client.post("/api/event/", body, format="json")
    eid = created.json()["id"]
    put = client.put(f"/api/event/{eid}/", {**body, "title": "Evento v2"}, format="json")
    patch = client.patch(f"/api/event/{eid}/", {"description": "desc"}, format="json")
    deleted = client.delete(f"/api/event/{eid}/")
    snapshot.assert_match(
        {
            "post": [created.status_code, created.json()],
            "put": [put.status_code, put.json()],
            "patch": [patch.status_code, patch.json()],
            "delete": [deleted.status_code, deleted.content.decode()],
        }
    )


def test_event_create_validation_error(deterministic_ids, app_admin, api_client, snapshot):
    snapshot.response(api_client(app_admin).post("/api/event/", {"start_datetime": "ayer"}, format="json"))


@pytest.mark.parametrize(
    "query",
    ["year=2026", "year=2026&month=3", "year=2026&month=3&day=10", "year=2026&month=3&day=31",
     "year=2026&month=12", "year=2026&day=10", "year=2030"],
    ids=lambda q: q.replace("=", "_").replace("&", "-"),
)  # fmt: skip
def test_event_by_date(query, events, api_client, snapshot):
    resp = api_client().get(f"/api/event/by-date/?{query}")
    snapshot.assert_match({"status": resp.status_code, "titles": [e["title"] for e in resp.json()]})


@pytest.mark.parametrize(
    "query",
    ["", "year=abc", "year=2026&month=x", "year=2026&month=13", "year=2026&month=2&day=31", "year=0"],
    ids=lambda q: q.replace("=", "_").replace("&", "-") or "no_params",
)  # fmt: skip
def test_event_by_date_errors(query, events, api_client, snapshot):
    snapshot.response(api_client().get(f"/api/event/by-date/?{query}"))


# ---------------------- /api/test/* ----------------------------------------
# Retirados del router (SEC-3): eran AllowAny y destructivos. Ver test_known_bugs.


def test_test_viewset_has_no_list_route(deterministic_ids, api_client):
    assert api_client().get("/api/test/").status_code == 404
