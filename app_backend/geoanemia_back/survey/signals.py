from django.db.models.signals import post_delete
from django.dispatch import receiver
from .models import FormImportTask

@receiver(post_delete, sender=FormImportTask)
def auto_delete_files_on_delete(sender, instance, **kwargs):
    """
    Señal que se dispara AUTOMÁTICAMENTE al borrar un FormImportTask.
    Elimina los archivos físicos (S3/Local) para no dejar huérfanos.
    """
    if instance.original_file:
        instance.original_file.delete(save=False)
        
    if instance.error_file:
        instance.error_file.delete(save=False)