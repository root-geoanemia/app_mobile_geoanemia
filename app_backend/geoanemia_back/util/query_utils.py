from django.conf import settings


def apply_role_based_nurse_filter(queryset, request, nurse_field="user"):
    """
    Abstracción RBAC: Filtra el queryset basándose en el rol (Admin vs Enfermera).
    - ADMIN: Ve todo, o filtra por 'nurse_id' si se envía en la URL.
    - ENFERMERA: si settings.NURSE_SEES_ONLY_OWN es True, solo ve sus propios
      registros; si es False (por defecto) ve los de todas las enfermeras.
    
    :param nurse_field: El nombre del campo ForeignKey en el modelo (ej: 'user' o 'uploader').
    """
    user = request.user
    is_admin = getattr(user, 'is_admin', False) or user.is_superuser

    if is_admin:
        nurse_id = request.query_params.get('nurse_id')
        if nurse_id:
            # Construimos el filtro dinámicamente. Ej: filter(uploader_id=5)
            filter_kwargs = {f"{nurse_field}_id": nurse_id}
            queryset = queryset.filter(**filter_kwargs)
    elif settings.NURSE_SEES_ONLY_OWN:
        # Modo túnel para la enfermera
        filter_kwargs = {nurse_field: user}
        queryset = queryset.filter(**filter_kwargs)

    return queryset