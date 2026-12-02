"""Utilidades de assertions para los tests de contrato."""

from __future__ import annotations

import io
import json
import re

import openpyxl

XLSX_CT = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"


def xlsx_rows(content: bytes) -> list[list]:
    wb = openpyxl.load_workbook(io.BytesIO(content))
    return [list(r) for r in wb.active.iter_rows(values_only=True)]


def attachment_filename(resp) -> str:
    m = re.fullmatch(r"attachment; filename=(.+)", resp.headers["Content-Disposition"])
    assert m, resp.headers.get("Content-Disposition")
    return m.group(1)


def describe_file(resp, *, kind: str) -> dict:
    """Resumen estable de una descarga: status, content-type, filename, contenido."""
    out = {
        "status": resp.status_code,
        "content_type": resp.headers.get("Content-Type"),
        "filename": attachment_filename(resp),
    }
    if kind == "xlsx":
        out["rows"] = xlsx_rows(resp.content)
    elif kind == "csv":
        out["text"] = resp.content.decode("utf-8-sig")
    elif kind == "json":
        out["json"] = json.loads(resp.content)
    return out


def describe_response(resp) -> dict:
    ctype = resp.headers.get("Content-Type", "")
    out: dict = {"status": resp.status_code}
    if "json" in ctype:
        try:
            out["body"] = json.loads(resp.content)
        except ValueError:
            out["body"] = resp.content.decode("utf-8", "replace")
    elif resp.content:
        out["content_type"] = ctype
        out["body"] = (
            f"<{len(resp.content)} bytes html>"
            if "html" in ctype
            else resp.content.decode("utf-8", "replace")[:500]
        )
    return out
