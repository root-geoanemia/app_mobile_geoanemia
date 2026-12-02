from rest_framework import viewsets, mixins, status
from geoanemia_back.util.permissions import IsNurseOrAdmin as IsNurseOrAdminPermission
from geoanemia_back.survey.models import FormImportTask
from geoanemia_back.survey.api.serializers.import_serializers import FormImportTaskSerializer
from geoanemia_back.util.query_utils import apply_role_based_nurse_filter
from rest_framework.response import Response
from rest_framework.decorators import action


class FormImportTaskViewSet(mixins.DestroyModelMixin, viewsets.ReadOnlyModelViewSet):
    """
    API para listar el historial de cargas de archivos (Importaciones).
    Usado por el frontend para pintar la tabla inicial.
    """
    serializer_class = FormImportTaskSerializer
    permission_classes = [IsNurseOrAdminPermission]

    def get_queryset(self):
        queryset = FormImportTask.objects.select_related('form', 'uploader').order_by('-created')
        
        # MAGIA DRY:
        queryset = apply_role_based_nurse_filter(queryset, self.request, nurse_field='uploader')
        
        form_id = self.request.query_params.get('form_id')
        if form_id:
            queryset = queryset.filter(form_id=form_id)
            
        return queryset
    
    def destroy(self, request, *args, **kwargs):
        """
        API 1: Eliminar un historial de importación de uno por uno.
        Endpoint: DELETE /api/survey/imports/{id}/
        """
        instance = self.get_object()

        # Seguridad de Rol: Si es enfermera, validamos que no borre el archivo de otra.
        # (El Admin tiene pase libre)
        is_admin = getattr(request.user, 'is_admin', False) or request.user.is_superuser
        
        if not is_admin and instance.uploader != request.user:
            return Response(
                {"error": "No tienes permiso para eliminar un registro que no subiste."},
                status=status.HTTP_403_FORBIDDEN
            )

        task_id = instance.id
        instance.delete()
        
        return Response(
            {"message": f"El registro de importación {task_id} fue eliminado."},
            status=status.HTTP_200_OK # O HTTP_204_NO_CONTENT
        )

    @action(detail=False, methods=['delete'], url_path='delete-all')
    def delete_all(self, request):
        """
        API 2: Eliminar masivamente el historial.
        ¡Aprovecha la magia DRY del get_queryset!
        """
        # queryset ya viene filtrado. Si es enfermera, trae solo los suyos. 
        # Si es Admin, trae TODOS (o los de la enfermera especificada en ?nurse_id=)
        queryset = self.get_queryset()
        
        is_admin = getattr(request.user, 'is_admin', False) or request.user.is_superuser

        # Seguro anti-desastres (Solo se lo exigimos al Admin si no filtró por enfermera)
        if is_admin and not request.query_params.get('nurse_id'):
            confirm_all = request.query_params.get('confirm_delete_all', '').lower() == 'true'
            if not confirm_all:
                return Response(
                    {"error": "ALERTA: Para vaciar todo el historial del hospital, envía '?confirm_delete_all=true'. Si solo quieres limpiar los de una enfermera, usa '?nurse_id=X'."},
                    status=status.HTTP_400_BAD_REQUEST
                )

        count = queryset.count()
        if count == 0:
            return Response(
                {"message": "No hay registros en el historial para eliminar."},
                status=status.HTTP_404_NOT_FOUND
            )

        # Borrado de un solo golpe en la BD
        queryset.delete()

        return Response(
            {"message": f"Limpieza completada. Se eliminaron {count} registros del historial de importaciones."},
            status=status.HTTP_200_OK
        )