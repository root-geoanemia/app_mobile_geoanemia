from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from django.db import transaction
from django.db.models import Prefetch
from django.http import HttpResponse
from rest_framework.parsers import MultiPartParser, FormParser


from geoanemia_back.survey.api.serializers.form_serializers import FormSerializer, FormFirstSerializer
from geoanemia_back.survey.models import Form, Question, QuestionOption
from geoanemia_back.util.permissions import IsNurseOrAdmin as IsNurseOrAdminPermission


# 🚀 IMPORTAMOS EL FACTORY EN LUGAR DE LA FUNCIÓN DIRECTA
from geoanemia_back.survey.services.exports.factory import ExportFactory
from geoanemia_back.survey.services.exports.utils import EXPORT_FORMATS, generate_export_filename

from geoanemia_back.survey.models import FormImportTask
from geoanemia_back.survey.tasks import run_form_import_task

class FormViewSet(viewsets.ReadOnlyModelViewSet):
    """
    ViewSet para listar formularios y recuperar detalles de formularios específicos.
    """
    serializer_class = FormSerializer
    permission_classes = [IsNurseOrAdminPermission]

    def get_queryset(self):
        options_prefetch = Prefetch(
            'options',
            queryset=QuestionOption.objects.filter(is_active=True).order_by('order')
        )

        questions_prefetch = Prefetch(
            'questions',
            queryset=Question.objects.filter(is_active=True).order_by('order').prefetch_related(options_prefetch)
        )

        return Form.objects.filter(is_active=True).order_by("order").prefetch_related(questions_prefetch)

    @action(detail=True, methods=["get"], url_path="first")
    def first(self, request, pk=None):
        form = self.get_object()
        serializer = FormFirstSerializer(form, context={'request': request})
        return Response(serializer.data)

    @action(detail=True, methods=["get"], url_path="export-template")
    def export_template(self, request, pk=None):
        """
        Descarga una plantilla vacía.
        Soporta formato: ?format=excel (default), csv, json
        """
        requested_format = request.query_params.get('format', 'excel').lower()

        # 1. Validación usando nuestra constante global
        if requested_format not in EXPORT_FORMATS:
            return Response(
                {"error": f"Formato '{requested_format}' no soportado."}, 
                status=status.HTTP_400_BAD_REQUEST
            )

        form = self.get_object()
        questions = list(form.questions.all())
        
        # 2. Obtener configuración y generar nombre estandarizado
        config = EXPORT_FORMATS[requested_format]
        base_name = f"Plantilla_{form.name or form.id}"
        
        # ¡Aquí usamos el nuevo helper con include_timestamp=True!
        filename = generate_export_filename(base_name, config['ext'], include_timestamp=True)

        try:
            # 3. Llamar al Factory
            strategy = ExportFactory.get_strategy(export_type="template", file_format=requested_format)
            buffer = strategy.generate(filename, data=None, questions=questions)
            
            # 4. Retornar archivo
            response = HttpResponse(buffer.getvalue(), content_type=config['content_type'])
            response["Content-Disposition"] = f"attachment; filename={filename}"
            return response

        except ValueError as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)
        except Exception as e:
            return Response({"error": f"Error interno: {str(e)}"}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
        

    @action(detail=True, methods=["post"], url_path="import", parser_classes=[MultiPartParser, FormParser])
    def import_data(self, request, pk=None):
        """
        Recibe un archivo (Excel, CSV, JSON) e inicia el proceso asíncrono de importación.
        """
        form = self.get_object()
        uploaded_file = request.FILES.get('file')

        # 1. Validación Fail-Fast
        if not uploaded_file:
            return Response(
                {"error": "No se proporcionó ningún archivo en el campo 'file'."}, 
                status=status.HTTP_400_BAD_REQUEST
            )

        # (Opcional) Validar extensión aquí si lo deseas
        ext = str(uploaded_file.name).split('.')[-1].lower()
        if ext not in ['xlsx', 'xls', 'csv', 'json']:
             return Response(
                {"error": "Formato no soportado. Usa Excel, CSV o JSON."}, 
                status=status.HTTP_400_BAD_REQUEST
            )

        # 2. Crear la tarea en la base de datos (Estado PENDING)
        import_task = FormImportTask.objects.create(
            form=form,
            uploader=request.user,
            original_file=uploaded_file,
            status=FormImportTask.ImportStatus.PENDING
        )

        # 3. Lanzar la tarea de Celery en segundo plano
        # Se encola DESPUÉS del commit (ATOMIC_REQUESTS=True): si no, el worker
        # podría buscar la tarea antes de que exista y dejarla en PENDING para siempre.
        transaction.on_commit(lambda: run_form_import_task.delay(import_task.id))

        # 4. Responder inmediatamente al frontend
        return Response({
            "message": "Archivo recibido. La importación ha comenzado.",
            "task_id": import_task.id,
            "status": import_task.status
        }, status=status.HTTP_202_ACCEPTED)