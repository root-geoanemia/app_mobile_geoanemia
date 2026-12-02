from django.http import HttpResponse  # Import HttpResponse for serving the file
from rest_framework import status
from rest_framework import viewsets
from rest_framework.decorators import action
from django.db.models import Prefetch
from rest_framework.response import Response
from geoanemia_back.survey.api.serializers.form_serializers import FormResponseDetailSerializer
from geoanemia_back.survey.api.serializers.form_serializers import FormResponseListSerializer
from geoanemia_back.survey.api.serializers.form_serializers import FormResponseSerializer
from geoanemia_back.survey.models import Answer
from geoanemia_back.survey.models import FormResponse
from geoanemia_back.util.permissions import IsNurseOrAdmin as IsNurseOrAdminPermission , IsAdmin
from geoanemia_back.survey.services.response_filters import apply_response_search
from geoanemia_back.survey.services.response_analytics import (
    get_grouped_location_data,
    get_total_location_count
)
from geoanemia_back.survey.selectors import get_responses_for_export, get_unique_questions_for_forms
from geoanemia_back.survey.services.question_service import get_questions_for_forms


from geoanemia_back.survey.services.exports.factory import ExportFactory
from geoanemia_back.survey.services.exports.utils import EXPORT_FORMATS, generate_export_filename
from geoanemia_back.util.query_utils import apply_role_based_nurse_filter

def _is_admin(user):
    return bool(getattr(user, "is_admin", False) or user.is_superuser)


class FormResponseViewSet(viewsets.ModelViewSet):
    """
    ViewSet para gestionar las respuestas de formularios.
    Optimizado con prefetch_related para alto rendimiento.
    """
    # El queryset base (se sobrescribe en get_queryset, pero DRF lo usa para metadata)
    queryset = FormResponse.objects.all()
    permission_classes = [IsNurseOrAdminPermission]

    def get_serializer_class(self):
        """
        Selecciona el serializer adecuado según la acción.
        """
        if self.action in ["retrieve", "answers_detail"]:
            return FormResponseDetailSerializer
        
        # Usamos el ListSerializer para 'list' y 'my_responses'
        if self.action in ["list", "my_responses"]:
            return FormResponseListSerializer
            
        return FormResponseSerializer

    def get_queryset(self):
        """
        Obtiene el queryset optimizado para la nueva arquitectura RBAC.
        """
        # 1. OPTIMIZACIÓN DE RELACIONES (JOINs)
        queryset = FormResponse.objects.select_related('form', 'user', 'patient')

        # 2. OPTIMIZACIÓN DE RESPUESTAS (Prefetch)
        queryset = queryset.prefetch_related(
            Prefetch(
                'answers',
                queryset=Answer.objects.select_related('question').order_by('question__order')
            )
        ).order_by("-created")

        # 3. BIFURCACIÓN RBAC Y FILTROS POR ENFERMERA (MAGIA DRY)
        # Si es Admin, trae todo o filtra por ?nurse_id. Si es Enfermera, aísla sus datos.
        queryset = apply_role_based_nurse_filter(queryset, self.request, nurse_field="user")

        # 4. FILTRO: Búsqueda General (Tu servicio existente)
        search_query = self.request.query_params.get('search', None)
        if search_query:
            queryset = apply_response_search(queryset, search_query)

        # 5. FILTRO: Por ID de Paciente
        patient_id = self.request.query_params.get('patient_id', None)
        if patient_id:
            queryset = queryset.filter(patient__id=patient_id)

        # 6. FILTRO: Por ID de Formulario
        form_id = self.request.query_params.get('form_id', None)
        if form_id:
            queryset = queryset.filter(form_id=form_id)

        return queryset
    
    def _scoped_responses(self):
        """FormResponse visibles para el usuario (RBAC), sin prefetch ni filtros extra."""
        return apply_role_based_nurse_filter(FormResponse.objects.all(), self.request, nurse_field="user")

    def _clean_param(self, request, param_name):
        """
        Obtiene un parámetro del query string y limpia valores "basura" 
        como 'null', 'undefined' o cadenas vacías que suele enviar el frontend.
        """
        val = request.query_params.get(param_name)
        if val in [None, '', 'null', 'undefined', 'None']:
            return None
        return val
    
    def destroy(self, request, *args, **kwargs):
        """
        API 1: Eliminar UNA sola respuesta (DELETE /api/survey/form-responses/{id}/)
        """
        # Obtenemos el registro que se quiere borrar
        instance = self.get_object()
        
        # Validación de Seguridad: ¿Esta respuesta es tuya?
        if instance.user != request.user:
             return Response(
                {"error": "No tienes permiso para eliminar un registro que no creaste."},
                status=status.HTTP_403_FORBIDDEN
            )

        response_id = instance.id
        
        # Elimina el FormResponse y sus Answers. 
        # El paciente (User) queda INTACTO en la base de datos.
        instance.delete()
        
        return Response(
            {"message": f"El registro {response_id} ha sido eliminado exitosamente."},
            status=status.HTTP_200_OK # O 204_NO_CONTENT
        )
    
    @action(detail=False, methods=['delete'], url_path='delete-all-mine')
    def delete_all_mine(self, request):
        """
        API 2: Eliminar TODAS mis respuestas (DELETE /api/survey/form-responses/delete-all-mine/)
        """
        # Filtramos directamente por la enfermera autenticada en el token
        responses_to_delete = FormResponse.objects.filter(user=request.user)
        
        # Contamos cuántos registros hay antes de borrar
        count = responses_to_delete.count()

        if count == 0:
            return Response(
                {"message": "No tienes registros para eliminar."},
                status=status.HTTP_404_NOT_FOUND
            )

        # Borrado masivo a nivel de base de datos (Ultra rápido)
        # Esto elimina en cascada las Answers, pero NO toca a los pacientes.
        responses_to_delete.delete()

        return Response(
            {"message": f"Limpieza completada. Se han eliminado {count} registros de tu cuenta."},
            status=status.HTTP_200_OK
        )

    # NOTA: El método 'create' lo eliminé. 
    # El comportamiento por defecto de ModelViewSet ya hace exactamente lo mismo:
    # pasa el contexto {'request': request}, valida y guarda. No es necesario sobrescribirlo.

    @action(
        detail=False, 
        methods=['delete'], 
        url_path='delete-by-nurse', 
        permission_classes=[IsAdmin] # SOBRESCRITURA DE SEGURIDAD: Solo Admins
    )
    def delete_by_nurse(self, request):
        """
        API 3 (Exclusiva Admin): Eliminar TODAS las respuestas de una enfermera específica.
        Endpoint: DELETE /api/survey/form-responses/delete-by-nurse/?nurse_id={id}
        """
        # 1. Validamos que el Admin haya enviado el parámetro obligatorio
        nurse_id = request.query_params.get('nurse_id')

        if not nurse_id:
            # Sin nurse_id se eliminan TODAS las respuestas. Es intencional:
            # lo usa el botón "Eliminar todo" de la app (solo administradores).
            responses_to_delete = FormResponse.objects.all()
        else:
            responses_to_delete = FormResponse.objects.filter(user_id=nurse_id)


        # 2. Consultamos directamente a la base de datos
        # (Usamos FormResponse.objects directo en lugar de self.get_queryset() 
        # para evitar re-evaluar la lógica de prefetch y optimizar la velocidad del DELETE)
        
        # Contamos cuántos registros hay antes de borrar
        count = responses_to_delete.count()

        if count == 0:
            return Response(
                {"message": f"No se encontraron registros para la enfermera con ID {nurse_id}."},
                status=status.HTTP_404_NOT_FOUND
            )

        # 3. Borrado masivo a nivel de SQL (Optimizado)
        # Se lleva en cascada las Answers, pero respeta la tabla de Pacientes.
        responses_to_delete.delete()

        return Response(
            {"message": f"Limpieza completada. Se han eliminado {count} registros de la enfermera {nurse_id}."},
            status=status.HTTP_200_OK
        )

    @action(
        detail=False,
        methods=["post"],
        url_path="admin-delete",
        permission_classes=[IsAdmin],  # SOLO administradores
    )
    def admin_delete(self, request):
        """
        (Exclusiva Admin) Elimina respuestas de formulario (FormResponse) por id.

        NO toca el formulario (Form) ni sus preguntas/opciones: SOLO borra los
        FormResponse indicados y, en cascada, sus Answers. Pacientes y
        enfermeras quedan intactos (relación SET_NULL).

        El front manda uno o varios ids:
            {"ids": [12, 15, 20]}     (varios)
            {"id": 12}                (uno solo)

        Respuestas:
          200 -> {detail, deleted_form_responses, deleted_total, not_found}
          400 -> no se enviaron ids o no son enteros
          403 -> no es administrador
          404 -> ningún FormResponse coincide con esos ids
        """
        raw_ids = request.data.get("ids", request.data.get("id"))
        if raw_ids in (None, "", []):
            return Response(
                {
                    "detail": (
                        "Debes enviar 'ids' (lista) o 'id' del/los FormResponse "
                        "a eliminar."
                    ),
                },
                status=status.HTTP_400_BAD_REQUEST,
            )

        # Normalizamos a lista (acepta un id suelto o una lista de ids).
        if not isinstance(raw_ids, (list, tuple)):
            raw_ids = [raw_ids]

        try:
            ids = [int(x) for x in raw_ids]
        except (TypeError, ValueError):
            return Response(
                {"detail": "Todos los ids deben ser números enteros."},
                status=status.HTTP_400_BAD_REQUEST,
            )

        qs = FormResponse.objects.filter(id__in=ids)
        found_ids = list(qs.values_list("id", flat=True))
        not_found = [i for i in ids if i not in found_ids]

        if not found_ids:
            return Response(
                {
                    "detail": "No se encontró ningún FormResponse con esos ids.",
                    "not_found": not_found,
                },
                status=status.HTTP_404_NOT_FOUND,
            )

        # Borra los FormResponse y, en cascada, sus Answers.
        # El Form, sus Question y QuestionOption NO se tocan.
        deleted_total, deleted_by_model = qs.delete()

        return Response(
            {
                "detail": (
                    f"Se eliminaron {len(found_ids)} respuesta(s) de formulario."
                ),
                "deleted_form_responses": found_ids,
                "deleted_total": deleted_total,
                "deleted_by_model": deleted_by_model,
                "not_found": not_found,
            },
            status=status.HTTP_200_OK,
        )

    @action(detail=False, methods=["get"], url_path="my-responses")
    def my_responses(self, request):
        """
        Obtiene las respuestas creadas por el usuario autenticado.
        """
        # La autenticación ya la manejan los permission_classes o el default de DRF,
        # pero mantenemos la guardia por seguridad explícita si prefieres.
        if not request.user.is_authenticated:
            return Response(
                {"detail": "No autenticado."}, 
                status=status.HTTP_401_UNAUTHORIZED
            )

        # get_queryset() aplica el RBAC: la enfermera solo ve sus registros,
        # el administrador ve todos (o filtra con ?nurse_id).
        queryset = self.get_queryset()

        page = self.paginate_queryset(queryset)
        if page is not None:
            serializer = self.get_serializer(page, many=True)
            return self.get_paginated_response(serializer.data)

        serializer = self.get_serializer(queryset, many=True)
        return Response(serializer.data)

    @action(detail=True, methods=["get"], url_path="answers")
    def answers_detail(self, request, pk=None):
        """
        NOTA: Esta acción es redundante si usas el 'retrieve' estándar de DRF
        (/api/formresponses/{pk}/). Pero la optimizamos por si la necesitas explícitamente.
        """
        form_response = self.get_object() # get_object() ya maneja el 404 automáticamente

        # Permisos (Asegurar que sea su respuesta o sea administrador)
        if form_response.user and form_response.user != request.user and not _is_admin(request.user):
            return Response({"detail": "No autorizado."}, status=status.HTTP_403_FORBIDDEN)

        serializer = self.get_serializer(form_response)
        return Response(serializer.data)

    @action(detail=False, methods=["get"], url_path="my-responses-by-location")
    def my_responses_by_location(self, request):
        """
        Devuelve datos agrupados por distrito y fecha (Ejecutado 100% en BD).
        """
        # 1. Obtener y limpiar parámetros
        district = self._clean_param(request, 'district')
        month = self._clean_param(request, 'month')
        year = self._clean_param(request, 'year')

        # 2. Llamar al servicio para obtener la data cruda desde la BD
        raw_data = get_grouped_location_data(self._scoped_responses(), district, month, year)

        # 3. Formatear la salida (Añadimos el campo 'period')
        formatted_results = [
            {
                "district": item['district'],
                "month": item['month'],
                "year": item['year'],
                "children": item['children'],
                "period": f"{item['month']}-{item['year']}"
            }
            for item in raw_data
        ]

        return Response(formatted_results, status=status.HTTP_200_OK)

    @action(detail=False, methods=["get"], url_path="total-responses-by-location")
    def total_responses(self, request):
        """
        Devuelve el total absoluto de registros filtrados.
        """
        # 1. Obtener y limpiar parámetros
        district = self._clean_param(request, 'district')
        month = self._clean_param(request, 'month')
        year = self._clean_param(request, 'year')

        # 2. Llamar al servicio
        total_children = get_total_location_count(self._scoped_responses(), district, month, year)

        # 3. Respuesta JSON
        period_str = "all"
        if month or year:
            period_str = f"{month or 'all'}-{year or 'all'}"

        result = [{
            "district": district or "all",
            "month": month or "all",
            "year": year or "all",
            "children": total_children,
            "period": period_str
        }]

        return Response(result, status=status.HTTP_200_OK)
    
    def _export_data(self, requested_format, base_name, queryset, questions):
        """Helper interno para no repetir el código de exportación en cada action."""
        if requested_format not in EXPORT_FORMATS:
            return Response({"error": f"Formato '{requested_format}' no soportado."}, status=status.HTTP_400_BAD_REQUEST)

        config = EXPORT_FORMATS[requested_format]
        filename = generate_export_filename(base_name, config['ext'], include_timestamp=True)

        try:
            strategy = ExportFactory.get_strategy(export_type="data", file_format=requested_format)
            buffer = strategy.generate(filename, data=queryset, questions=questions)
            
            response = HttpResponse(buffer.getvalue(), content_type=config['content_type'])
            response["Content-Disposition"] = f"attachment; filename={filename}"
            return response

        except Exception as e:
            return Response({"error": f"Error exportando datos: {str(e)}"}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
    
    @action(detail=True, methods=["get"], url_path="export-excel")
    def export_excel(self, request, pk=None):
        requested_format = request.query_params.get('format', 'excel').lower()
        form_response = self.get_object()
        questions = get_questions_for_forms([form_response.form_id])
        
        base_name = f"Response_{form_response.identifier or form_response.id}"
        
        # Pasamos una lista con 1 elemento porque el strategy espera iterables
        return self._export_data(requested_format, base_name, [form_response], questions)

    @action(detail=False, methods=["get"], url_path="export-excel-by-location")
    def export_excel_by_location(self, request):
        """
        Exporta respuestas filtradas a Excel.
        Usa Selectors para la lectura eficiente de datos.
        """
        requested_format = request.query_params.get('format', 'excel').lower()
        
        district = self._clean_param(request, 'district')
        month = self._clean_param(request, 'month')
        year = self._clean_param(request, 'year')

        if not all([district, month, year]):
            return Response({"error": "Faltan parámetros: district, month, year."}, status=status.HTTP_400_BAD_REQUEST)

        f_district = None if district == 'all' else district
        f_month = None if month == 'all' else month
        f_year = None if year == 'all' else year

        queryset = get_responses_for_export(
            district=f_district, month=f_month, year=f_year, base_queryset=self._scoped_responses(),
        )

        if not queryset.exists():
            return Response({"detail": "No se encontraron datos."}, status=status.HTTP_204_NO_CONTENT)

        form_ids = queryset.values_list('form_id', flat=True).distinct()
        questions = get_unique_questions_for_forms(list(form_ids))

        safe_district = f_district if f_district else "Todos"
        base_name = f"Reporte_{safe_district}_{month}_{year}"

        return self._export_data(requested_format, base_name, queryset, questions)