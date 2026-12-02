from geoanemia_back.util.date_utils import calculate_months_diff

def build_excel_row(response, question_ids, special_q_ids):
    """
    Construye una lista simple [val1, val2, val3...] para una fila de Excel.
    
    Args:
        response: Objeto FormResponse.
        question_ids: Lista ordenada de IDs de preguntas (las columnas).
        special_q_ids: Dict con IDs especiales {'dni': 5, 'age': [8, 9]}.
    """
    # 1. Mapa de respuestas rápidas
    answer_map = {a.question_id: a.value for a in response.answers.all()}

    # 2. Datos Fijos (Metadatos)
    # Identificador: Prioridad User.identifier -> Respuesta DNI -> "S/N"
    dni_val = answer_map.get(special_q_ids.get('dni'), "")
    display_identifier = response.identifier or dni_val or "S/N"
    
    nurse_email = response.user.email if response.user else "Anónimo"
    created_date = response.created.strftime("%Y-%m-%d %H:%M") # Fecha FOTO

    row = [
        str(response.id),
        created_date,
        response.form.name if response.form else "",
        nurse_email,
        display_identifier,
    ]

    # 3. Datos Dinámicos (Preguntas)
    for q_id in question_ids:
        val = answer_map.get(q_id)

        # --- LÓGICA DE EDAD HISTÓRICA ---
        # Si el valor está vacío Y es una pregunta de edad...
        if val is None and q_id in special_q_ids.get('age', []):
            val = _calculate_historical_age(response)

        row.append(val if val is not None else "")

    return row

def _calculate_historical_age(response):
    """Helper privado para extraer fechas y calcular."""
    birthdate = None
    
    # Buscamos fecha de nacimiento en Paciente o Usuario
    if response.patient:
        birthdate = response.patient.birthdate
    elif response.user and response.user.birthdate:
        birthdate = response.user.birthdate
    
    if birthdate:
        # Usamos la utilidad creada en el paso 1
        return str(calculate_months_diff(birthdate, response.created))
    
    return ""