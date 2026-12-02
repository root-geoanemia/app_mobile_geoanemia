from datetime import datetime

# Constante global para los formatos soportados y sus Content-Types
EXPORT_FORMATS = {
    'excel': {
        'ext': 'xlsx',
        'content_type': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
    },
    'csv': {
        'ext': 'csv',
        'content_type': 'text/csv'
    },
    'json': {
        'ext': 'json',
        'content_type': 'application/json'
    }
}

def generate_export_filename(base_name: str, ext: str, include_timestamp: bool = True) -> str:
    """
    Genera un nombre de archivo estandarizado limpiando espacios.
    Opcionalmente añade la fecha y hora exacta.
    
    Args:
        base_name: Nombre base (ej: "Plantilla_Formulario 1")
        ext: Extensión sin punto (ej: "xlsx")
        include_timestamp: Si es True, añade la fecha y hora.
        
    Returns:
        str: Nombre final (ej: "Plantilla_Formulario_1_02_03_2026_1430.xlsx")
    """
    # Limpiamos espacios y caracteres raros básicos
    safe_name = str(base_name).replace(" ", "_")
    
    if include_timestamp:
        # Formato: DD_MM_YYYY_HHMM (Ej: 02_03_2026_1430)
        timestamp = datetime.now().strftime("%d_%m_%Y_%H%M")
        return f"{safe_name}_{timestamp}.{ext}"
        
    return f"{safe_name}.{ext}"


METADATA_SCHEMA = {
    #'id': {
    #    'header': 'ID',
    #    'help_text': '(Solo lectura - Vacío para nuevos)',
    #    'type': 'readonly'
    #},
    'created_date': {
        'header': 'Fecha Registro',
        'help_text': '(AAAA-MM-DD HH:MM) *Obligatorio',
        'type': 'datetime',
        'model_field': 'created'
    },
    #'nurse_email': {
    #    'header': 'Enfermera (Email)',
    #    'help_text': '(Ej: maria@posta.com)',
    #    'type': 'string',
    #    'model_field': 'user__email'
    #},
    #'patient_identifier': {
    #    'header': 'DNI Paciente',
    #    'help_text': '(8 dígitos) *Obligatorio',
    #    'type': 'string',
    #    'model_field': 'identifier'
    #}
}