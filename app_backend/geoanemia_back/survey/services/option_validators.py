from django.core.exceptions import ValidationError
from django.utils.translation import gettext_lazy as _

def validate_option_association(option):
    """Verifica que la opción esté vinculada a una pregunta."""
    if not option.question:
        raise ValidationError(_("La opción debe estar asociada a una pregunta."))

def validate_question_type_for_option(option):
    """
    Regla de Negocio: Las opciones solo pueden crearse para preguntas de tipo 'LIST'.
    """
    # Si no tiene pregunta, fallará en la validación anterior, así que aquí retornamos seguro.
    if not option.question:
        return

    if option.question.type_question != "list":
        raise ValidationError({
            "question": _("Las opciones solo pueden asociarse a preguntas de tipo 'Lista'.")
        })

def validate_single_default_option(option):
    """
    Regla de Negocio: Solo puede existir UNA opción por defecto activa por pregunta.
    """
    # 1. Si no es default o no está activa, no hay conflicto posible.
    if not (option.is_default and option.is_active):
        return

    # 2. Si no hay pregunta asociada, salimos (ya fallará en otra validación)
    if not option.question:
        return

    # --- CORRECCIÓN CRÍTICA ---
    # Si la pregunta asociada NO tiene ID (pk), significa que estamos creando
    # la pregunta y las opciones al mismo tiempo (Inline Admin).
    # En este caso, NO podemos consultar la BD porque la pregunta "no existe" aún.
    # Asumimos que es válido por ahora (la validación de formset del admin o frontend debe manejar duplicados en memoria).
    if option.question.pk is None:
        return 

    # Obtenemos la clase del modelo dinámicamente
    QuestionOption = option.__class__

    # Buscamos otras opciones de la MISMA pregunta que sean default y estén activas
    defaults_query = QuestionOption.objects.filter(
        question=option.question,
        is_default=True,
        is_active=True
    )

    # Si estamos EDITANDO la opción (ya tiene PK), nos excluimos a nosotros mismos
    if option.pk:
        defaults_query = defaults_query.exclude(pk=option.pk)

    if defaults_query.exists():
        raise ValidationError({
            "is_default": _("Ya existe otra opción por defecto activa para esta pregunta.")
        })

def validate_text_and_value_content(option):
    """
    Regla de Negocio: Debe existir al menos Texto o Valor. No ambos vacíos.
    (Esta validación corre DESPUÉS de la normalización de datos).
    """
    txt = str(option.option_text or "").strip()
    val = str(option.value or "").strip()

    if not txt and not val:
        raise ValidationError(_("Debes ingresar al menos el 'Texto de la Opción' o el 'Valor'. No pueden estar ambos vacíos."))


def validate_option_config(option):
    """
    Función MAESTRA que orquesta las validaciones de una Opción.
    """
    validate_option_association(option)
    validate_question_type_for_option(option)
    validate_single_default_option(option)
    validate_text_and_value_content(option)