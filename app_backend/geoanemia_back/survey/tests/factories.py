"""Factories del dominio survey.

Notas importantes del codigo real que estas factories respetan:

* ``Question.save()`` con ``order`` (default 1) entra a ``insert_at_position`` y
  EMPUJA a las demas preguntas; por eso ``QuestionFactory`` calcula un ``order``
  creciente por formulario (1, 2, 3...) para que el orden sea el de creacion.
* ``Form.is_active`` tiene default ``None`` (no ``True``); ``/api/survey/form/``
  solo lista formularios con ``is_active=True``.
* ``Q_ID_LOCATION = 1`` esta hardcodeado en ``survey/selectors.py`` y
  ``survey/services/response_analytics.py``: la pregunta de localizacion debe
  tener pk=1 (ver ``build_anemia_form``).
"""

from __future__ import annotations

import factory
from django.core.management.color import no_style
from django.db import connection
from factory.django import DjangoModelFactory

from geoanemia_back.survey.models import Answer
from geoanemia_back.survey.models import Form
from geoanemia_back.survey.models import FormImportTask
from geoanemia_back.survey.models import FormResponse
from geoanemia_back.survey.models import Question
from geoanemia_back.survey.models import QuestionOption
from geoanemia_back.users.tests.factories import NurseFactory

Q_ID_LOCATION = 1  # espejo de survey.selectors.Q_ID_LOCATION


class FormFactory(DjangoModelFactory):
    class Meta:
        model = Form

    name = factory.Sequence(lambda n: f"Formulario {n}")
    description = "Formulario de prueba"
    is_active = True
    order = factory.LazyAttribute(lambda o: Form.objects.count() + 1)


def _next_question_order(obj) -> int:
    if not obj.form:
        return 1
    return Question.objects.filter(form=obj.form).count() + 1


class QuestionFactory(DjangoModelFactory):
    """Pregunta de texto por defecto. Usa traits para otros tipos/mapeos.

    Ejemplos::

        QuestionFactory(form=f, number=True)
        QuestionFactory(form=f, list_type=True)           # + QuestionOptionFactory
        QuestionFactory(form=f, text=True, dni=True)      # mapping=username
        QuestionFactory(form=f, age_in_months=True)       # calculated
        QuestionFactory(form=f, list_type=True, location=True, id=1)
    """

    class Meta:
        model = Question

    class Params:
        # --- tipos ---
        list_type = factory.Trait(type_question="list")
        number = factory.Trait(type_question="number", is_decimal=True, is_integer=False)
        integer = factory.Trait(type_question="number", is_integer=True, is_decimal=False)
        text = factory.Trait(type_question="text")
        date = factory.Trait(type_question="date")
        datetime_q = factory.Trait(type_question="datetime")
        url = factory.Trait(type_question="url")
        calculated = factory.Trait(type_question="calculated")
        age_in_months = factory.Trait(type_question="calculated", calculation_code="AGE_IN_MONTHS")
        bmi = factory.Trait(type_question="calculated", calculation_code="BMI")
        anemia_risk = factory.Trait(type_question="calculated", calculation_code="ANEMIA_RISK")
        # --- mapeos a paciente ---
        dni = factory.Trait(patient_field_mapping="username")
        first_name = factory.Trait(patient_field_mapping="first_name")
        last_name = factory.Trait(patient_field_mapping="last_name")
        birthdate = factory.Trait(patient_field_mapping="birthdate")
        location = factory.Trait(patient_field_mapping="location")
        email = factory.Trait(patient_field_mapping="email")

    form = factory.SubFactory(FormFactory)
    question_text = factory.Sequence(lambda n: f"Pregunta {n}")
    type_question = "text"
    category = "Datos personales"
    is_required = False
    is_active = True
    order = factory.LazyAttribute(_next_question_order)


class QuestionOptionFactory(DjangoModelFactory):
    class Meta:
        model = QuestionOption

    question = factory.SubFactory(QuestionFactory, list_type=True)
    option_text = factory.Sequence(lambda n: f"Opcion {n}")
    value = factory.LazyAttribute(lambda o: o.option_text)
    is_default = False
    is_active = True
    order = factory.LazyAttribute(
        lambda o: QuestionOption.objects.filter(question=o.question).count() + 1
    )


class FormResponseFactory(DjangoModelFactory):
    class Meta:
        model = FormResponse

    form = factory.SubFactory(FormFactory)
    user = factory.SubFactory(NurseFactory)
    patient = None
    identifier = None
    status = "submitted"


class AnswerFactory(DjangoModelFactory):
    class Meta:
        model = Answer

    form_response = factory.SubFactory(FormResponseFactory)
    question = factory.SubFactory(QuestionFactory)
    value = "valor"


class FormImportTaskFactory(DjangoModelFactory):
    class Meta:
        model = FormImportTask

    form = factory.SubFactory(FormFactory)
    uploader = factory.SubFactory(NurseFactory)
    original_file = factory.django.FileField(filename="import.csv", data=b"a,b\n1,2\n")
    status = FormImportTask.ImportStatus.SUCCESS
    total_rows = 1
    successful_rows = 1
    failed_rows = 0


# ---------------------------------------------------------------------------
# Formulario realista de tamizaje de anemia
# ---------------------------------------------------------------------------
DISTRICTS = ["Lima", "Cusco", "Puno"]


def reset_pk_sequences() -> None:
    """Reinicia las secuencias PK (Postgres) para que los ids sean deterministas.

    Las secuencias no son transaccionales: sin esto los ids dependen del orden de
    los tests. Solo debe llamarse con las tablas vacias (cada test corre en una
    transaccion revertida y la BD de test arranca vacia).
    """
    from geoanemia_back.information.models import Event
    from geoanemia_back.information.models import Information
    from geoanemia_back.users.models import User
    from geoanemia_back.users.tests import factories as user_factories

    # Las Sequence de factory_boy son globales al proceso: reiniciarlas tambien.
    for fac in (FormFactory, QuestionFactory, QuestionOptionFactory, FormResponseFactory,
                AnswerFactory, FormImportTaskFactory, user_factories.UserFactory,
                user_factories.NurseFactory, user_factories.AdminFactory,
                user_factories.SuperuserFactory, user_factories.PatientFactory):
        fac.reset_sequence(0, force=True)

    models = [
        User, Form, Question, QuestionOption, FormResponse, Answer,
        FormImportTask, Event, Information,
    ]  # fmt: skip
    with connection.cursor() as cursor:
        for sql in connection.ops.sequence_reset_sql(no_style(), models):
            cursor.execute(sql)


def build_anemia_form() -> dict:
    """Crea el formulario de anemia. La pregunta de localizacion tiene pk=1.

    Requiere ``reset_pk_sequences()`` previo (fixture ``deterministic_ids``).
    Devuelve ``{"form", "q" (preguntas por clave corta), "opts"}``.
    """
    form = FormFactory(name="Tamizaje de Anemia", description="Ficha de tamizaje")
    q = {}
    q["location"] = QuestionFactory(
        form=form, question_text="Distrito", list_type=True,
        location=True, is_required=True, category="Localización",
    )  # fmt: skip
    # Primera pregunta con secuencias reiniciadas => pk=1 (lo exige el codigo real).
    assert q["location"].pk == Q_ID_LOCATION, "reset_pk_sequences() no se invoco"
    q["dni"] = QuestionFactory(
        form=form, question_text="DNI", text=True, dni=True, is_required=True,
        regex_validation=r"^\d{8}$", regex_error_message="El DNI debe tener 8 dígitos",
        min_length=8, max_length=8,
    )  # fmt: skip
    q["first_name"] = QuestionFactory(
        form=form, question_text="Nombres", text=True, first_name=True, is_required=True
    )
    q["last_name"] = QuestionFactory(
        form=form, question_text="Apellidos", text=True, last_name=True, is_required=True
    )
    q["birthdate"] = QuestionFactory(
        form=form, question_text="Fecha de nacimiento", date=True, birthdate=True,
        is_required=True,
    )  # fmt: skip
    q["email"] = QuestionFactory(form=form, question_text="Correo", text=True, email=True)
    q["age"] = QuestionFactory(
        form=form, question_text="Edad (meses)", age_in_months=True, category="Diagnóstico"
    )
    q["weight"] = QuestionFactory(
        form=form, question_text="Peso (kg)", number=True, category="Diagnóstico"
    )
    q["height"] = QuestionFactory(
        form=form, question_text="Talla (cm)", number=True, category="Diagnóstico"
    )
    q["hb"] = QuestionFactory(
        form=form, question_text="Hemoglobina", number=True, is_required=True,
        category="Diagnóstico",
    )  # fmt: skip
    q["supplement"] = QuestionFactory(
        form=form, question_text="¿Recibe suplemento?", list_type=True, category="Diagnóstico"
    )
    q["supplement_type"] = QuestionFactory(
        form=form, question_text="Tipo de suplemento", list_type=True,
        category="Diagnóstico", depends_on_question=q["supplement"],
    )  # fmt: skip
    q["notes"] = QuestionFactory(form=form, question_text="Observaciones", text=True)
    q["report_url"] = QuestionFactory(form=form, question_text="Enlace", url=True)
    q["control_at"] = QuestionFactory(
        form=form, question_text="Fecha y hora de control", datetime_q=True
    )

    opts: dict[str, dict] = {"location": {}, "supplement": {}, "supplement_type": {}}
    for d in DISTRICTS:
        opts["location"][d] = QuestionOptionFactory(question=q["location"], option_text=d, value=d)
    for t in ("Sí", "No"):
        opts["supplement"][t] = QuestionOptionFactory(
            question=q["supplement"], option_text=t, value=t, is_default=(t == "No")
        )
    for t in ("Hierro", "Multimicronutrientes"):
        opts["supplement_type"][t] = QuestionOptionFactory(
            question=q["supplement_type"], option_text=t, value=t
        )
    q["supplement_type"].visible_if_option = opts["supplement"]["Sí"]
    q["supplement_type"].save()
    # Una pregunta y una opcion inactivas: no deben aparecer en la API.
    QuestionFactory(form=form, question_text="Pregunta obsoleta", text=True, is_active=False)
    QuestionOptionFactory(
        question=q["location"], option_text="Obsoleto", value="Obsoleto", is_active=False
    )

    return {"form": form, "q": q, "opts": opts}


def valid_answers(q: dict, **overrides) -> list[dict]:
    """Payload de respuestas valido para el formulario de anemia.

    ``overrides``: clave corta -> valor (``None`` omite la pregunta).
    """
    values = {
        "location": "Lima",
        "dni": "70099798",
        "first_name": "Juan Carlos",
        "last_name": "Pérez López",
        "birthdate": "2024-01-10",
        "email": "juan@example.com",
        "weight": "10.5",
        "height": "80",
        "hb": "10.8",
        "supplement": "Sí",
        "supplement_type": "Hierro",
        "notes": "Sin novedades",
        "report_url": "https://example.com/informe",
        "control_at": "2026-03-15T09:30:00",
    }
    values.update(overrides)
    return [
        {"question_id": q[key].id, "value": val}
        for key, val in values.items()
        if val is not None
    ]


def make_anemia_response(
    anemia: dict,
    nurse,
    *,
    district: str = "Lima",
    dni: str = "70099798",
    first_name: str = "Juan",
    last_name: str = "Perez",
    birthdate: str | None = "2024-01-10",
    hb: str | None = "10.5",
    created=None,
    patient=None,
    identifier: str | None = None,
    **extra_values,
) -> FormResponse:
    """Crea FormResponse + Answers directamente por ORM (sin pasar por la API).

    Util para armar escenarios (varias enfermeras, fechas distintas) sin depender
    del servicio de sincronizacion de pacientes. ``extra_values``: clave corta ->
    valor (p.ej. ``notes="x"``).
    """
    kwargs = {}
    if created is not None:
        kwargs["created"] = created
    fr = FormResponseFactory(
        form=anemia["form"], user=nurse, patient=patient, identifier=identifier, **kwargs
    )
    values = {
        "location": district, "dni": dni, "first_name": first_name,
        "last_name": last_name, "birthdate": birthdate, "hb": hb,
    }  # fmt: skip
    values.update(extra_values)
    for key, val in values.items():
        if val is not None:
            AnswerFactory(form_response=fr, question=anemia["q"][key], value=val)
    return fr
