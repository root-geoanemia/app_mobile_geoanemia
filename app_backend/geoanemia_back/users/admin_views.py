import io
import json
from datetime import datetime
from django.core.management import call_command
from django.http import HttpResponse
from django.contrib.auth.decorators import user_passes_test
from django.utils.translation import gettext_lazy as _

# Solo superusuarios deberían poder bajar toda la base de datos
@user_passes_test(lambda u: u.is_superuser)
def download_backup(request):
    """
    Ejecuta 'dumpdata' y retorna un archivo JSON descargable.
    """
    # Buffer en memoria para capturar la salida del comando
    output = io.StringIO()
    
    # Llamamos al comando dumpdata
    # exclude=['auth.permission', 'contenttypes'] suele ser buena práctica para evitar conflictos al restaurar
    # indent=2 para que el JSON sea legible
    call_command(
        'dumpdata', 
        exclude=[
            'auth.permission', 
            'contenttypes', 
            'sessions', 
            'admin.logentry'
        ], 
        indent=2, 
        stdout=output
    )
    
    # Rebobinar el buffer al principio
    output.seek(0)
    
    # Preparar el nombre del archivo con fecha y hora
    timestamp = datetime.now().strftime("%Y-%m-%d_%H-%M")
    filename = f"backup_geoanemia_{timestamp}.json"
    
    # Crear la respuesta HTTP de descarga
    response = HttpResponse(
        output.read(), 
        content_type='application/json'
    )
    response['Content-Disposition'] = f'attachment; filename="{filename}"'
    
    return response