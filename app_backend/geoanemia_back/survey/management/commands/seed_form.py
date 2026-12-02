"""
Inicializa y valida la estructura del formulario de tamizaje (Form → Question → QuestionOption).

Uso:
    python manage.py seed_form              # carga el formulario solo si no existe y lo valida
    python manage.py seed_form --force      # sobrescribe la configuración por pk con la del fixture
    python manage.py seed_form --validate-only
    python manage.py seed_form --strict     # termina con error si la validación encuentra problemas

El fixture (survey/fixtures/form_seed.json) contiene SOLO configuración del formulario,
nunca pacientes ni respuestas. Conserva los ids originales porque partes del sistema
dependen de ellos (formulario id=1, pregunta "Distrito" id=1).
"""

from django.core.exceptions import ValidationError
from django.core.management import call_command
from django.core.management.base import BaseCommand
from django.core.management.base import CommandError
from django.db import transaction

from geoanemia_back.survey.models import Form
from geoanemia_back.survey.models import Question
from geoanemia_back.survey.models import QuestionOption

FIXTURE = "form_seed"
SEED_FORM_ID = 1


class Command(BaseCommand):
    help = "Carga (si no existe) y valida la estructura del formulario de tamizaje."

    def add_arguments(self, parser):
        parser.add_argument(
            "--force",
            action="store_true",
            help="Sobrescribe preguntas y opciones existentes con los valores del fixture.",
        )
        parser.add_argument(
            "--validate-only",
            action="store_true",
            help="No carga nada; solo valida la configuración actual.",
        )
        parser.add_argument(
            "--strict",
            action="store_true",
            help="Devuelve error si la validación encuentra problemas.",
        )

    def handle(self, *args, **options):
        if not options["validate_only"]:
            self._seed(force=options["force"])

        errors = self._validate()
        if errors:
            for err in errors:
                self.stderr.write(self.style.WARNING(f"  - {err}"))
            msg = f"Validación del formulario: {len(errors)} problema(s) encontrados."
            if options["strict"]:
                raise CommandError(msg)
            self.stderr.write(self.style.WARNING(msg))
        else:
            self.stdout.write(self.style.SUCCESS("Validación del formulario: OK."))

    def _seed(self, *, force):
        exists = Form.objects.filter(pk=SEED_FORM_ID).exists()
        if exists and not force:
            self.stdout.write(
                f"El formulario id={SEED_FORM_ID} ya existe; no se modifica "
                "(usa --force para sobrescribir con el fixture).",
            )
            return
        # loaddata guarda en modo "raw": respeta los ids y el orden del fixture
        # sin disparar el reordenamiento automático de Question.save(),
        # y reinicia las secuencias de Postgres.
        with transaction.atomic():
            call_command("loaddata", FIXTURE, verbosity=0)
        self.stdout.write(
            self.style.SUCCESS(
                f"Formulario cargado: {Question.objects.filter(form_id=SEED_FORM_ID).count()} preguntas, "
                f"{QuestionOption.objects.filter(question__form_id=SEED_FORM_ID).count()} opciones.",
            ),
        )

    def _validate(self):
        errors = []
        form = Form.objects.filter(pk=SEED_FORM_ID).first()
        if form is None:
            return [f"No existe el formulario id={SEED_FORM_ID}."]

        questions = list(
            Question.objects.filter(form=form, is_active=True).prefetch_related("options"),
        )
        if not Question.objects.filter(pk=1, form=form, patient_field_mapping="location").exists():
            errors.append("La pregunta id=1 debe ser la de ubicación (patient_field_mapping='location').")
        if not any(q.patient_field_mapping == "username" for q in questions):
            errors.append("Falta una pregunta mapeada al DNI (patient_field_mapping='username').")

        orders = [q.order for q in questions]
        if len(orders) != len(set(orders)):
            errors.append("Hay preguntas activas con el mismo 'order'.")

        for q in questions:
            try:
                q.full_clean()
            except ValidationError as exc:
                errors.append(f"Pregunta {q.pk} '{q.question_text}': {exc.messages}")
            active_options = [o for o in q.options.all() if o.is_active]
            if q.type_question == "list" and not active_options:
                errors.append(f"Pregunta {q.pk} '{q.question_text}' es de tipo lista y no tiene opciones.")
            for opt in active_options:
                try:
                    opt.full_clean()
                except ValidationError as exc:
                    errors.append(f"Opción {opt.pk} de la pregunta {q.pk}: {exc.messages}")
        return errors
