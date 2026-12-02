import re
from django.core.exceptions import ValidationError
from django.utils.translation import gettext_lazy as _

def validate_list_config(question):
    """Valida la configuración específica para preguntas de tipo LISTA."""
    # Solo podemos validar opciones si la pregunta ya existe en BD (tiene PK)
    if question.pk:
        if question.options.count() == 0:
            raise ValidationError({
                "type_question": _("Una pregunta de tipo 'Lista' debe tener al menos una opción creada.")
            })
        
        # Validar si se requiere un default (opcional, según tu regla de negocio)
        # if question.options.filter(is_default=True).count() == 0:
        #     raise ValidationError(...)

def validate_number_config(question):
    """Valida la configuración para preguntas NUMÉRICAS."""
    # 1. Coherencia de tipos (Entero vs Decimal)
    if not (question.is_integer or question.is_decimal):
        raise ValidationError({
            "type_question": _("Para preguntas numéricas, debe especificar si es 'Entero' o 'Decimal'.")
        })
    
    if question.is_integer and question.is_decimal:
        raise ValidationError({
            "type_question": _("Una pregunta no puede ser 'Entera' y 'Decimal' al mismo tiempo.")
        })

    # 2. Coherencia de Rangos (Min vs Max)
    if question.min_value is not None and question.max_value is not None:
        if question.min_value > question.max_value:
            raise ValidationError({
                "min_value": _(f"El valor mínimo ({question.min_value}) no puede ser mayor que el máximo ({question.max_value}).")
            })

def validate_text_config(question):
    """Valida la configuración para preguntas de TEXTO."""
    # 1. Longitud Máxima obligatoria (buena práctica para DB)
    if question.max_length is None or question.max_length <= 0:
        raise ValidationError({
            "max_length": _("Para preguntas de texto, debe definir una longitud máxima mayor a 0.")
        })

    # 2. Coherencia de Longitudes
    if question.min_length is not None and question.max_length is not None:
        if question.min_length > question.max_length:
            raise ValidationError({
                "min_length": _(f"La longitud mínima ({question.min_length}) no puede ser mayor que la máxima ({question.max_length}).")
            })

    # 3. Validación de Regex (Importante: verificar que el regex sea válido en Python)
    if question.regex_validation:
        try:
            re.compile(question.regex_validation)
        except re.error:
            raise ValidationError({
                "regex_validation": _("La expresión regular introducida no es válida.")
            })

def validate_dependencies(question):
    """Valida la lógica de preguntas dependientes (Padre/Hijo)."""
    if question.depends_on_question:
        # Evitar dependencia circular (Yo dependo de mí mismo)
        if question.depends_on_question == question:
            raise ValidationError({
                "depends_on_question": _("Una pregunta no puede depender de sí misma.")
            })
        
        # Opcional: Validar que la pregunta padre sea del mismo formulario
        if question.depends_on_question.form != question.form:
             raise ValidationError({
                "depends_on_question": _("La pregunta padre debe pertenecer al mismo formulario.")
            })

def validate_question_configuration(question):
    """
    Función MAESTRA que orquesta las validaciones según el tipo.
    Esta es la única que llamaremos desde el modelo.
    """
    # Mapa de estrategias de validación
    validators_map = {
        "list": validate_list_config,
        "number": validate_number_config,
        "text": validate_text_config,
    }

    # 1. Ejecutar validador específico si existe para el tipo
    validator_func = validators_map.get(question.type_question)
    if validator_func:
        validator_func(question)

    # 2. Ejecutar validaciones globales (como dependencias)
    validate_dependencies(question)


def validate_question_options_consistency(question_instance):
    """
    Valida la integridad de las opciones DEPUÉS de que se han guardado en la BD.
    Se usa principalmente en el Admin o al finalizar una creación compleja.
    """
    # Solo aplica para preguntas tipo LISTA
    if question_instance.type_question != "list":
        return

    # Consultamos las opciones activas (ya guardadas en BD)
    current_options = question_instance.options.filter(is_active=True)
    default_options = current_options.filter(is_default=True)

    # Regla 1: Debe tener opciones
    if not current_options.exists():
        # Nota: En el Admin, lanzar ValidationError aquí se mostrará como un mensaje de error arriba
        raise ValidationError(_("Una pregunta de tipo 'Lista' debe tener al menos una opción activa creada."))

    # Regla 2: Debe tener un default (si tu regla de negocio lo exige)
    if not default_options.exists():
        raise ValidationError(_("Una pregunta de tipo 'Lista' debe tener al menos una opción marcada 'Por defecto'."))