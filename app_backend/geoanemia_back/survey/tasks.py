import csv
import io
import os
from celery import shared_task
from django.core.files.base import ContentFile
from asgiref.sync import async_to_sync
from channels.layers import get_channel_layer

from geoanemia_back.survey.models import FormImportTask
from geoanemia_back.survey.services.imports.import_service import process_form_import

# Límites propios: el default global (soft 60 s) corta importaciones grandes.
@shared_task(soft_time_limit=10 * 60, time_limit=12 * 60)
def run_form_import_task(import_task_id):
    """
    Tarea en segundo plano que procesa el archivo de importación.
    """
    # 1. Recuperamos la tarea de la base de datos
    try:
        task = FormImportTask.objects.select_related('form', 'uploader').get(id=import_task_id)
    except FormImportTask.DoesNotExist:
        return "Tarea no encontrada"

    # Idempotencia: solo una ejecución puede pasar de PENDING a PROCESSING
    # (evita duplicar respuestas si Celery reintenta o re-entrega el mensaje).
    claimed = FormImportTask.objects.filter(
        pk=task.pk, status=FormImportTask.ImportStatus.PENDING,
    ).update(status=FormImportTask.ImportStatus.PROCESSING)
    if not claimed:
        return task.status

    channel_layer = get_channel_layer()
    # uploader puede ser NULL (SET_NULL) si se borró el usuario.
    group_name = f"user_{task.uploader_id}_imports" if task.uploader_id else None

    # Helper para notificar al frontend por WebSocket
    def notify_frontend():
        # Serializamos los datos básicos para enviarlos por el socket
        message = {
            "task_id": task.id,
            "status": task.status,
            "successful_rows": task.successful_rows,
            "failed_rows": task.failed_rows,
            "error_file_url": task.error_file.url if task.error_file else None,
            "error_message": task.error_message
        }
        if group_name is None:
            return
        async_to_sync(channel_layer.group_send)(
            group_name,
            {"type": "import_status_update", "message": message}
        )

    try:
        # 2. Actualizamos estado a Procesando y notificamos
        task.status = FormImportTask.ImportStatus.PROCESSING
        notify_frontend()

        # 3. Detectar formato y preparar archivo
        file_extension = os.path.splitext(task.original_file.name)[1].lower()
        
        # Abrimos el archivo físico
        with task.original_file.open('rb') as file_obj:
            # 4. LA LLAMADA AL MOTOR (Nuestro import_service.py)
            success_count, error_rows = process_form_import(
                file_obj=file_obj, 
                file_format=file_extension, 
                form=task.form, 
                nurse_user=task.uploader
            )

        task.successful_rows = success_count
        task.failed_rows = len(error_rows)
        task.total_rows = success_count + len(error_rows)

        # 5. Generar archivo de errores si los hubo
        if error_rows:
            _generate_and_save_error_file(task, error_rows)
            task.status = FormImportTask.ImportStatus.PARTIAL_SUCCESS
        else:
            task.status = FormImportTask.ImportStatus.SUCCESS

    except Exception as e:
        # Fallo crítico (Ej: Archivo corrupto, formato inválido)
        task.status = FormImportTask.ImportStatus.FAILED
        task.error_message = str(e)
        import traceback
        traceback.print_exc()

    finally:
        # 6. Guardamos el resultado final y notificamos al frontend por última vez
        task.save()
        notify_frontend()

    return task.status


def _generate_and_save_error_file(task, error_rows):
    """
    Toma los diccionarios con errores y genera un CSV adjunto a la tarea.
    """
    if not error_rows:
        return
        
    # Extraemos todas las llaves (cabeceras) del primer error, más la columna "errores"
    headers = list(error_rows[0].keys())
    
    # Escribimos en memoria usando StringIO
    string_buffer = io.StringIO()
    writer = csv.DictWriter(string_buffer, fieldnames=headers)
    
    writer.writeheader()
    for row in error_rows:
        writer.writerow(row)
        
    # Convertimos a bytes (utf-8-sig para que Excel lo lea bien con tildes)
    file_content = ContentFile(string_buffer.getvalue().encode('utf-8-sig'))
    
    # Guardamos en el FileField de Django
    safe_name = task.form.name.replace(" ", "_")
    error_filename = f"Errores_{safe_name}_{task.id}.csv"
    task.error_file.save(error_filename, file_content, save=False)