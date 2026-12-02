from django.db.models import Q, CharField, TextField, DateField, DateTimeField, IntegerField
from datetime import datetime

class GlobalSearchMixin:
    search_param = 'search'  # Nombre del parámetro en la URL

    def get_search_filters(self, queryset, search_value):
        """
        Genera dinámicamente los filtros para todos los campos de texto, numéricos y fecha
        del modelo del queryset.
        """
        model = queryset.model
        filters = Q()
        date_value = None

        # Intentamos parsear el valor como fecha
        try:
            date_value = datetime.strptime(search_value, "%Y-%m-%d").date()
        except ValueError:
            pass

        for field in model._meta.get_fields():
            # Campos de texto
            if isinstance(field, (CharField, TextField)):
                filters |= Q(**{f"{field.name}__icontains": search_value})
            # Campos de fecha
            elif date_value and isinstance(field, (DateField, DateTimeField)):
                filters |= Q(**{f"{field.name}__date": date_value})
            # Campos numéricos (si el valor buscado es un número)
            elif search_value.isdigit() and isinstance(field, IntegerField):
                filters |= Q(**{f"{field.name}": int(search_value)})
        return filters

    def filter_queryset(self, queryset):
        """
        Sobrescribe el queryset para aplicar la búsqueda global sin duplicados.
        """
        queryset = super().filter_queryset(queryset)
        search_value = self.request.query_params.get(self.search_param)
        if search_value:
            filters = self.get_search_filters(queryset, search_value)
            queryset = queryset.filter(filters).distinct()  # <<< aquí evitamos duplicados
        return queryset