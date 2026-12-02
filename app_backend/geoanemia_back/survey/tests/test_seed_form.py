import pytest
from django.core.management import call_command

from geoanemia_back.survey.models import Form
from geoanemia_back.survey.models import Question
from geoanemia_back.survey.models import QuestionOption

pytestmark = pytest.mark.django_db


def test_seed_form_loads_structure_and_validates():
    call_command("seed_form", "--strict")

    assert Form.objects.filter(pk=1).exists()
    assert Question.objects.filter(form_id=1).count() == 47
    assert QuestionOption.objects.filter(question__form_id=1).count() == 63
    assert Question.objects.get(pk=1).patient_field_mapping == "location"
    assert Question.objects.get(pk=11).calculation_code == "AGE_IN_MONTHS"


def test_seed_form_is_idempotent_and_keeps_admin_changes():
    call_command("seed_form")
    Question.objects.filter(pk=2).update(question_text="Centro de Salud (editado)")

    call_command("seed_form")

    assert Question.objects.get(pk=2).question_text == "Centro de Salud (editado)"
    assert Question.objects.filter(form_id=1).count() == 47


def test_seed_form_force_restores_fixture():
    call_command("seed_form")
    Question.objects.filter(pk=2).update(question_text="Centro de Salud (editado)")

    call_command("seed_form", "--force")

    assert Question.objects.get(pk=2).question_text == "Centro de Salud"


def test_seed_form_sequences_are_reset_after_load():
    call_command("seed_form")

    q = Question.objects.create(
        form_id=1,
        question_text="Pregunta nueva",
        type_question="text",
        category="Diagnóstico",
        order=0,
    )

    assert q.pk > 51
