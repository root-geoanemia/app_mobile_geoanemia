from django.db.models import Prefetch
from geoanemia_back.survey.models import FormResponse, Answer, Question

# Constante para la pregunta de Localización (Distrito)
Q_ID_LOCATION = 1

def get_responses_for_export(*, district=None, month=None, year=None, base_queryset=None):
    """
    SELECTOR: Recupera un QuerySet de respuestas optimizado para exportación masiva.
    Aplica filtros estrictos por distrito, mes y año.
    
    Args:
        district (str|None): Valor exacto del distrito.
        month (int|str|None): Número de mes.
        year (int|str|None): Número de año.
        base_queryset (QuerySet|None): Queryset ya restringido por rol (RBAC).
            Si es None se parte de todas las respuestas.
    """
    # 1. Base Optimizada (Evita N+1 queries)
    # Traemos Form y User con select_related (JOIN).
    # Traemos las Answers y sus Questions con prefetch_related (2 queries optimizadas).
    base = FormResponse.objects.all() if base_queryset is None else base_queryset
    qs = base.select_related("form", "user").prefetch_related(
        Prefetch('answers', queryset=Answer.objects.select_related('question'))
    ).order_by("-created")

    # 2. Filtrado por Ubicación (Pregunta ID 1)
    if district:
        qs = qs.filter(
            answers__question__id=Q_ID_LOCATION,
            answers__value=district
        )

    # 3. Filtrado por Fecha
    if month and str(month).isdigit():
        qs = qs.filter(created__month=int(month))
    
    if year and str(year).isdigit():
        qs = qs.filter(created__year=int(year))

    # Usamos distinct() porque al filtrar por relaciones (answers) pueden salir duplicados
    return qs.distinct()


def get_unique_questions_for_forms(form_ids):
    """
    SELECTOR: Obtiene las preguntas únicas y ordenadas para una lista de formularios.
    Se usa para construir la cabecera del Excel.
    """
    return list(
        Question.objects.filter(form_id__in=form_ids)
        .order_by("order")  # Orden visual (ej: Pregunta 1, 2, 3...)
        .distinct()
    )