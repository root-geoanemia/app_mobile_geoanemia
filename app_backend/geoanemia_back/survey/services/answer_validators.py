import re
import decimal
from datetime import date, datetime
from django.core.exceptions import ValidationError
from django.core.validators import URLValidator
from django.utils.translation import gettext_lazy as _
from django.db.models import Q

def validate_required(question, value):
    """Verifica si la respuesta es obligatoria."""
    if question.is_required and (value is None or value.strip() == ""):
        raise ValidationError(_("Esta pregunta es obligatoria y no puede estar vacía."))

def validate_list_answer(question, value):
    """Valida respuestas de tipo LISTA."""
    # Validamos contra 'value' (código interno), NO contra 'option_text'
    # Solo permitimos opciones activas.
    q_option_value= Q(value=value)
    q_option_option_text= Q(option_text=value)
    if not question.options.filter(q_option_value | q_option_option_text, is_active=True).exists():
        raise ValidationError(_(f"'{value}' no es una opción válida para esta pregunta."))

def validate_number_answer(question, value):
    """
    Valida respuestas numéricas.
    """
    try:
        # Usamos Decimal para precisión exacta
        num_val = decimal.Decimal(str(value)) 
    except (decimal.InvalidOperation, TypeError, ValueError):
        raise ValidationError(_("La respuesta debe ser un número válido."))

    if not num_val.is_finite():  # NaN / Infinity
        raise ValidationError(_("La respuesta debe ser un número válido."))

    # 1. Validación de Entero
    if question.is_integer:
        if num_val % 1 != 0:
            raise ValidationError(_("La respuesta debe ser un número entero sin decimales."))

    # 2. Validación MATEMÁTICA (Valor Mínimo/Máximo)
    # Úsalo para edad, temperatura, hemoglobina, etc.
    #if question.min_value is not None and num_val < question.min_value:
    #    raise ValidationError(_(f"El valor no puede ser menor a {question.min_value}."))
        
    #if question.max_value is not None and num_val > question.max_value:
    #    raise ValidationError(_(f"El valor no puede ser mayor a {question.max_value}."))

    # 3. Validación de LONGITUD (Cantidad de dígitos)
    # Solo aplica si tu modelo Question tiene configurados min_length/max_length
    # Si estabas usando min_value para longitud, te recomiendo cambiarlo a min_length en la BD.
    
    val_str = str(int(num_val)) if question.is_integer else str(num_val)
    # Quitamos el punto decimal y el signo negativo para contar solo dígitos
    clean_len = len(val_str.replace('.', '').replace('-', ''))

    if question.min_length is not None and clean_len < question.min_length:
         raise ValidationError(_(f"El número debe tener al menos {question.min_length} dígitos."))

    if question.max_length is not None and clean_len > question.max_length:
         raise ValidationError(_(f"El número no puede tener más de {question.max_length} dígitos."))
    
def validate_text_answer(question, value):
    """Valida respuestas de tipo TEXTO (Longitud y Regex)."""
    length = len(value)
    
    # 1. Validación de Longitud
    if question.min_length and length < question.min_length:
        raise ValidationError(_(f"El texto debe tener al menos {question.min_length} caracteres."))
    
    if question.max_length and length > question.max_length:
        raise ValidationError(_(f"El texto no puede exceder {question.max_length} caracteres."))

    # 2. Validación de Expresiones Regulares (Regex)
    if question.regex_validation:
        if not re.match(question.regex_validation, value):
            msg = question.regex_error_message or _("El formato no es válido.")
            raise ValidationError(msg)

def validate_date_answer(question, value):
    """Valida formato de FECHA (YYYY-MM-DD)."""
    try:
        date.fromisoformat(value)
    except ValueError:
        raise ValidationError(_("La respuesta debe ser una fecha válida (YYYY-MM-DD)."))

def validate_datetime_answer(question, value):
    """Valida formato de FECHA Y HORA (ISO 8601)."""
    try:
        datetime.fromisoformat(value)
    except ValueError:
        raise ValidationError(_("La respuesta debe ser una fecha y hora válida."))

def validate_url_answer(question, value):
    """Valida formato de URL."""
    validator = URLValidator()
    try:
        validator(value)
    except ValidationError:
        raise ValidationError(_("La respuesta debe ser una URL válida."))

def validate_answer_logic(answer_instance):
    """
    Función MAESTRA que orquesta la validación de una respuesta.
    Se llama desde Answer.clean().
    """
    if not answer_instance.question_id:
        raise ValidationError(_("La respuesta debe estar asociada a una pregunta."))

    question = answer_instance.question
    value = answer_instance.value

    # 1. Validar Obligatoriedad (Global)
    validate_required(question, value)

    # Si no es obligatorio y está vacío, no seguimos validando formato
    if not question.is_required and (value is None or value.strip() == ""):
        return

    # 2. Validaciones Específicas por Tipo (Strategy Pattern)
    validators_map = {
        "list": validate_list_answer,
        "number": validate_number_answer,
        "text": validate_text_answer,
        "date": validate_date_answer,
        "datetime": validate_datetime_answer,
        "url": validate_url_answer,
        # "calculated": logic_if_needed, 
    }

    validator_func = validators_map.get(question.type_question)
    if validator_func:
        validator_func(question, value)