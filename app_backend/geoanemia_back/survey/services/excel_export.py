import openpyxl
from openpyxl.styles import Font, Alignment
from openpyxl.utils import get_column_letter
from django.http import HttpResponse

def generate_form_response_excel_2(filename: str, form_responses, questions) -> HttpResponse:
    """
    Genera un Excel usando el mapeo semántico para identificar columnas clave.
    """
    wb = openpyxl.Workbook()
    ws = wb.active
    ws.title = "Data Export"

    # --- 1. DETECCIÓN SEMÁNTICA ---
    # En lugar de buscar la palabra "DNI", buscamos el mapeo 'username'
    # que definimos en el modelo Question.
    dni_question_id = next(
        (q.id for q in questions if q.patient_field_mapping == "username"), 
        None
    )

    # --- 2. PREPARAR ENCABEZADOS ---
    question_texts = [q.question_text for q in questions]
    question_ids = [q.id for q in questions] # Mantenemos orden para luego mapear

    # Definimos columnas fijas
    # Sugerencia: Agregamos 'Estado' y 'Fecha' que son útiles
    headers = ["ID", "Formulario", "Enfermera/Usuario", "Identificador Paciente"] + question_texts
    ws.append(headers)

    # Estilar encabezados
    for cell in ws[1]:
        cell.font = Font(bold=True, color="FFFFFF")
        cell.fill = openpyxl.styles.PatternFill(start_color="4F81BD", end_color="4F81BD", fill_type="solid")
        cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)

    # --- 3. ITERAR RESPUESTAS ---
    for response in form_responses:
        # Mapa de acceso rápido O(1)
        answer_map = {a.question_id: a.value for a in response.answers.all()}

        # A. Obtener el DNI desde la respuesta a la pregunta específica
        dni_val = answer_map.get(dni_question_id, "")

        # B. Lógica del "Identificador Visual" para el Excel
        # Prioridad 1: El patient_identifier generado del usuario real (si existe y está vinculado)
        # Prioridad 2: El campo 'identifier' guardado en el FormResponse
        # Prioridad 3: El valor de la respuesta DNI
        
        display_identifier = ""
        
        # Si la respuesta está vinculada a un paciente (User)
        if response.identifier:
             display_identifier = response.identifier
        elif dni_val:
             display_identifier = dni_val
        else:
             display_identifier = "S/N"

        # Email de la enfermera que llenó el form
        nurse_email = response.user.email if response.user else "Anónimo"

        # Construir fila
        row = [
            str(response.id),               # ID
            response.form.name if response.form else "", # Formulario
            nurse_email,                    # Enfermera
            display_identifier,             # Identificador Paciente
        ]

        # Agregar respuestas dinámicas en orden
        row += [answer_map.get(q_id, "") for q_id in question_ids]

        ws.append(row)

    # --- 4. AJUSTE VISUAL AUTOMÁTICO ---
    for col in ws.columns:
        max_len = 0
        column = col[0].column_letter # Get the column name
        
        for cell in col:
            try:
                if cell.value:
                    max_len = max(max_len, len(str(cell.value)))
            except:
                pass
        
        adjusted_width = (max_len + 2)
        # Límites para que no se vea ni muy estrecho ni infinito
        ws.column_dimensions[column].width = min(max(adjusted_width, 10), 60)

    # --- 5. RESPUESTA HTTP ---
    response = HttpResponse(
        content_type="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
    )
    response["Content-Disposition"] = f"attachment; filename={filename}"
    wb.save(response)

    return response