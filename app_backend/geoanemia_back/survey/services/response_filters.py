from django.db.models import Q

def apply_response_search(queryset, search_query):
    """
    Filtro de búsqueda general (Barra de búsqueda).
    Busca por semántica (Mapeo) en lugar de IDs fijos.
    """
    if not search_query:
        return queryset

    search_query = search_query.strip()
    q_objects = Q()
    
    # 1. Campos directos de la respuesta
    q_objects |= Q(status__icontains=search_query)
    q_objects |= Q(identifier__icontains=search_query)

    # 2. Campos relacionados
    q_objects |= Q(form__name__icontains=search_query)
    q_objects |= Q(user__email__icontains=search_query)
    # Si quieres buscar por nombre de la enfermera también:
    q_objects |= Q(user__first_name__icontains=search_query)
    q_objects |= Q(user__last_name__icontains=search_query)

    # 3. Búsqueda SEMÁNTICA en Respuestas (Adiós IDs fijos)
    
    # Busca en cualquier pregunta mapeada como DNI (username)
    q_objects |= Q(
        answers__question__patient_field_mapping="username", 
        answers__value__icontains=search_query
    )
    
    # Busca en cualquier pregunta mapeada como Fecha de Nacimiento
    q_objects |= Q(
        answers__question__patient_field_mapping="birthdate", 
        answers__value__icontains=search_query
    )
    
    # Busca en cualquier pregunta mapeada como Nombre o Apellido
    q_objects |= Q(
        answers__question__patient_field_mapping__in=["first_name", "last_name"], 
        answers__value__icontains=search_query
    )

    return queryset.filter(q_objects).distinct()


def filter_responses_for_export(queryset, district, month, year):
    """
    Filtro para reportes de Excel.
    Usa el mapeo 'location' para encontrar el distrito.
    """
    # 1. Normalización
    f_district = None if district == 'all' else district
    f_month = None if month == 'all' else month
    f_year = None if year == 'all' else year

    # 2. Filtrado por Ubicación (SEMÁNTICO)
    if f_district:
        # Buscamos la pregunta que tenga el mapping 'location'
        queryset = queryset.filter(
            answers__question__patient_field_mapping="location",
            answers__value=f_district
        )

    # 3. Filtrado por Fecha
    if f_month and str(f_month).isdigit():
        queryset = queryset.filter(created__month=int(f_month))
    
    if f_year and str(f_year).isdigit():
        queryset = queryset.filter(created__year=int(f_year))

    return queryset.distinct()