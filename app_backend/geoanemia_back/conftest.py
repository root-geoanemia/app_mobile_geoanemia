"""Fixtures compartidas.

Infra de tests de caracterizacion / contrato:

* ``snapshot``: compara JSON normalizado contra ``<dir del test>/snapshots/...``.
  ``UPDATE_SNAPSHOTS=1 pytest`` regenera los archivos.
* Usuarios por rol (``nurse``, ``other_nurse``, ``app_admin``, ``superuser``,
  ``patient_user``) con emails/DNIs fijos.
* ``api_client(user=None)``: cliente DRF con JWT real (o anonimo) que NO relanza
  excepciones del servidor (un bug 500 se observa como status 500).
* ``anemia``: formulario realista de anemia (pregunta de localizacion con pk=1).
* Tiempo congelado (2026-03-15 12:00 UTC), secuencias PK reiniciadas, Celery en
  modo eager y channel layer en memoria.
"""

from __future__ import annotations

import hashlib
import json
import os
import re
from pathlib import Path

import pytest
from freezegun import freeze_time
from rest_framework.test import APIClient
from rest_framework_simplejwt.tokens import RefreshToken

from geoanemia_back.survey.tests.helpers import describe_response
from geoanemia_back.users.models import User
from geoanemia_back.users.tests.factories import AdminFactory
from geoanemia_back.users.tests.factories import NurseFactory
from geoanemia_back.users.tests.factories import PatientFactory
from geoanemia_back.users.tests.factories import SuperuserFactory
from geoanemia_back.users.tests.factories import UserFactory

FROZEN_NOW = "2026-03-15 12:00:00"
UPDATE_SNAPSHOTS = os.environ.get("UPDATE_SNAPSHOTS", "") not in ("", "0", "false")

# --------------------------------------------------------------------------
# Infra comun
# --------------------------------------------------------------------------


@pytest.fixture(autouse=True)
def _media_storage(settings, tmpdir) -> None:
    settings.MEDIA_ROOT = tmpdir.strpath


@pytest.fixture(autouse=True)
def _inmemory_channel_layer(settings) -> None:
    """Sin Redis: el channel layer vive en memoria."""
    settings.CHANNEL_LAYERS = {
        "default": {"BACKEND": "channels.layers.InMemoryChannelLayer"}
    }


@pytest.fixture(autouse=True)
def _celery_eager():
    """``task.delay()`` se ejecuta sincronicamente (sin broker)."""
    from celery import current_app

    previous = current_app.conf.task_always_eager
    current_app.conf.task_always_eager = True
    yield
    current_app.conf.task_always_eager = previous


@pytest.fixture
def user(db) -> User:
    return UserFactory()


@pytest.fixture
def frozen_time():
    # real_asyncio: el channel layer en memoria usa asyncio (async_to_sync).
    with freeze_time(FROZEN_NOW, real_asyncio=True) as frozen:
        yield frozen


@pytest.fixture
def deterministic_ids(db, frozen_time):
    """Reinicia las secuencias PK: ids estables entre ejecuciones/orden de tests."""
    from geoanemia_back.survey.tests.factories import reset_pk_sequences

    reset_pk_sequences()


# --------------------------------------------------------------------------
# Usuarios por rol (datos fijos => snapshots estables)
# --------------------------------------------------------------------------


@pytest.fixture
def nurse(deterministic_ids) -> User:
    return NurseFactory(
        email="nurse@geoanemia.test", username="10000002",
        first_name="Nora", last_name="Enfermera", license_number_text="CEP-0001",
    )  # fmt: skip


@pytest.fixture
def other_nurse(deterministic_ids) -> User:
    return NurseFactory(
        email="nurse2@geoanemia.test", username="10000003",
        first_name="Olga", last_name="Otra", license_number_text="CEP-0002",
    )  # fmt: skip


@pytest.fixture
def app_admin(deterministic_ids) -> User:
    return AdminFactory(
        email="admin@geoanemia.test", username="10000001",
        first_name="Ana", last_name="Admin",
    )  # fmt: skip


@pytest.fixture
def superuser(deterministic_ids) -> User:
    return SuperuserFactory(
        email="root@geoanemia.test", username="10000009",
        first_name="Root", last_name="Super",
    )  # fmt: skip


@pytest.fixture
def patient_user(deterministic_ids) -> User:
    return PatientFactory(
        username="55555555", first_name="Pablo", last_name="Paciente"
    )


@pytest.fixture
def api_client(frozen_time):
    """Fabrica de clientes: ``api_client()`` anonimo, ``api_client(user)`` con JWT."""

    def _make(user: User | None = None) -> APIClient:
        client = APIClient(raise_request_exception=False)
        if user is not None:
            token = RefreshToken.for_user(user).access_token
            client.credentials(HTTP_AUTHORIZATION=f"Bearer {token}")
        return client

    return _make


@pytest.fixture
def role_users(nurse, other_nurse, app_admin, superuser, patient_user) -> dict:
    return {
        "anonymous": None,
        "patient": patient_user,
        "nurse_owner": nurse,
        "other_nurse": other_nurse,
        "admin": app_admin,
        "superuser": superuser,
    }


@pytest.fixture
def anemia(deterministic_ids):
    from geoanemia_back.survey.tests.factories import build_anemia_form

    return build_anemia_form()


# --------------------------------------------------------------------------
# Snapshots
# --------------------------------------------------------------------------

_JWT_RE = re.compile(r"^[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}$")
_UUID_RE = re.compile(
    r"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}", re.IGNORECASE
)
_VOLATILE_KEYS = {"uuid": "<uuid>", "access": "<jwt>", "refresh": "<jwt>", "token": "<jwt>"}
_UPLOAD_KEYS = {"original_file", "original_filename", "error_file", "file"}
# nombre de archivo con sufijo aleatorio de Django (``name_AbC123x.csv``) cuando hay colision
_RANDOM_SUFFIX_RE = re.compile(r"_[A-Za-z0-9]{7}(?=\.[A-Za-z0-9]+$)")
_TMP_MEDIA_RE = re.compile(r"/tmp/[^\"]*?/(imports|information|events)/")


def normalize(value, key: str | None = None):
    """Normaliza valores volatiles (uuids, tokens JWT, rutas temporales)."""
    if isinstance(value, dict):
        return {k: normalize(v, k) for k, v in value.items()}
    if isinstance(value, (list, tuple)):
        return [normalize(v, key) for v in value]
    if key in _VOLATILE_KEYS and isinstance(value, str):
        return _VOLATILE_KEYS[key]
    if isinstance(value, str):
        if key in _UPLOAD_KEYS:
            value = _RANDOM_SUFFIX_RE.sub("", value)
        if _JWT_RE.match(value):
            return "<jwt>"
        value = _UUID_RE.sub("<uuid>", value)
        value = _TMP_MEDIA_RE.sub(r"<media>/\1/", value)
        return value
    return value


class Snapshot:
    def __init__(self, request):
        node = request.node
        path = Path(str(node.fspath))
        safe = re.sub(r"[^A-Za-z0-9_.-]+", "_", node.name).strip("_")
        if len(safe) > 90:
            safe = safe[:80] + "_" + hashlib.sha1(node.name.encode()).hexdigest()[:8]  # noqa: S324
        self.base = path.parent / "snapshots" / path.stem
        self.name = safe
        self._counter = 0

    def _path(self, label: str | None) -> Path:
        if label is None:
            self._counter += 1
            label = "" if self._counter == 1 else f"__{self._counter}"
        else:
            label = f"__{label}"
        return self.base / f"{self.name}{label}.json"

    @staticmethod
    def dump(data) -> str:
        return (
            json.dumps(normalize(data), indent=2, sort_keys=True, ensure_ascii=False)
            + "\n"
        )

    def assert_match(self, data, label: str | None = None) -> None:
        path = self._path(label)
        actual = self.dump(data)
        if UPDATE_SNAPSHOTS:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(actual, encoding="utf-8")
            return
        if not path.exists():
            pytest.fail(
                f"Falta el snapshot {path}. Ejecuta con UPDATE_SNAPSHOTS=1 para crearlo.",
                pytrace=False,
            )
        expected = path.read_text(encoding="utf-8")
        if expected != actual:
            import difflib

            diff = "\n".join(
                difflib.unified_diff(
                    expected.splitlines(), actual.splitlines(),
                    "snapshot", "actual", lineterm="", n=2,
                )
            )  # fmt: skip
            pytest.fail(
                f"El contrato cambio ({path.name}). UPDATE_SNAPSHOTS=1 para aceptar.\n{diff}",
                pytrace=False,
            )

    def response(self, resp, label: str | None = None) -> None:
        """Snapshot de {status, content_type, body} de una respuesta JSON."""
        self.assert_match(describe_response(resp), label)


@pytest.fixture
def snapshot(request) -> Snapshot:
    return Snapshot(request)
