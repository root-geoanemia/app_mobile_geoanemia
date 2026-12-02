from geoanemia_back.survey.models import Question

def get_questions_for_forms(form_ids):
    """
    Obtiene todas las preguntas activas asociadas a una lista de IDs de formularios.
    Ordenadas por el orden del formulario y luego el orden de la pregunta.
    
    Args:
        form_ids (list): Lista de IDs de formularios [1, 2]
    """
    return Question.objects.filter(
        form_id__in=form_ids,
        is_active=True
    ).select_related('form').order_by('form__id', 'order')