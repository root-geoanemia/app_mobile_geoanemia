from django.db.models import Count, F
from django.db.models.functions import ExtractMonth, ExtractYear

# Constante para la pregunta de Localización
Q_ID_LOCATION = 1

def _apply_analytics_filters(queryset, district, month, year):
    """
    Helper interno que aplica los filtros SQL al queryset.
    """
    # Siempre filtramos por la pregunta de localización
    qs = queryset.filter(answers__question__id=Q_ID_LOCATION)

    if district:
        qs = qs.filter(answers__value=district)
    
    if month and month.isdigit():
        qs = qs.filter(created__month=int(month))
        
    if year and year.isdigit():
        qs = qs.filter(created__year=int(year))
        
    return qs

def get_grouped_location_data(base_queryset, district, month, year):
    """
    Agrupa los datos por distrito, mes y año usando el ORM de Django (Súper rápido).
    """
    filtered_qs = _apply_analytics_filters(base_queryset, district, month, year)

    # El ORM hace el GROUP BY en SQL directamente
    grouped_data = filtered_qs.values(
        district=F('answers__value'), # Renombramos el campo para el JSON
        month=ExtractMonth('created'),
        year=ExtractYear('created')
    ).annotate(
        children=Count('id')
    ).order_by('-year', '-month')

    return list(grouped_data)

def get_total_location_count(base_queryset, district, month, year):
    """
    Calcula el total absoluto de respuestas con los filtros aplicados.
    """
    filtered_qs = _apply_analytics_filters(base_queryset, district, month, year)
    
    # .aggregate hace un SUM en SQL, devolviendo un solo número
    total = filtered_qs.aggregate(total_children=Count('id'))['total_children']
    
    return total or 0