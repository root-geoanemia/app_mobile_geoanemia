import openpyxl
from openpyxl.styles import Font, Alignment, PatternFill
from django.http import HttpResponse

# Importamos nuestros nuevos módulos
from geoanemia_back.survey.services.excel_row_builder import build_excel_row

def generate_form_response_excel(filename: str, form_responses, questions) -> HttpResponse:
    wb = openpyxl.Workbook()
    ws = wb.active
    ws.title = "Data Export"

    # --- 1. CONFIGURACIÓN INICIAL ---
    # Identificamos IDs clave una sola vez
    special_q_ids = {
        'dni': next((q.id for q in questions if q.patient_field_mapping == "username"), None),
        'age': [q.id for q in questions if q.calculation_code == "AGE_IN_MONTHS" or q.patient_field_mapping == "age_month"]
    }
    question_ids = [q.id for q in questions]

    # --- 2. ENCABEZADOS ---
    static_headers = ["ID", "Fecha Registro", "Formulario", "Enfermera", "Identificador Paciente"]
    dynamic_headers = [q.question_text for q in questions]
    ws.append(static_headers + dynamic_headers)

    _apply_header_styles(ws[1]) # Helper de estilo abajo

    # --- 3. PROCESAMIENTO DE DATOS ---
    for response in form_responses:
        # Delegamos la lógica compleja al builder
        row = build_excel_row(response, question_ids, special_q_ids)
        ws.append(row)

    # --- 4. FINALIZACIÓN ---
    _auto_adjust_columns(ws) # Helper de estilo abajo
    
    response = HttpResponse(content_type="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")
    response["Content-Disposition"] = f"attachment; filename={filename}"
    wb.save(response)
    return response

# --- HELPERS DE ESTILO (Para no ensuciar la lógica principal) ---

def _apply_header_styles(row_cells):
    for cell in row_cells:
        cell.font = Font(bold=True, color="FFFFFF")
        cell.fill = PatternFill(start_color="4F81BD", end_color="4F81BD", fill_type="solid")
        cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)

def _auto_adjust_columns(ws):
    for col in ws.columns:
        max_len = 0
        column = col[0].column_letter
        for cell in col:
            if cell.value:
                max_len = max(max_len, len(str(cell.value)))
        ws.column_dimensions[column].width = min(max(max_len + 2, 10), 60)


def generate_form_template_excel(filename: str, questions) -> HttpResponse:
    """
    Genera un Excel vacío que sirve como plantilla de importación.
    Solo contiene las preguntas como encabezados, sin metadatos.
    """
    wb = openpyxl.Workbook()
    ws = wb.active
    ws.title = "Plantilla Importacion"

    # 1. ENCABEZADOS (Solo las preguntas, en orden)
    headers = [q.question_text for q in questions]
    ws.append(headers)

    # 2. ESTILOS (Reutilizamos tus funciones)
    _apply_header_styles(ws[1])
    
    # 3. FILA DE AYUDA (Opcional, pero muy recomendada para el usuario)
    # Agregamos una segunda fila indicando el tipo de dato esperado
    help_row = []
    for q in questions:
        help_text = f"({q.get_type_question_display()})"
        if q.is_required:
            help_text += " *Obligatorio"
        help_row.append(help_text)
    
    ws.append(help_row)
    
    # Ponemos la fila de ayuda en cursiva y texto gris para que se note que es una guía
    from openpyxl.styles import Font
    for cell in ws[2]:
        cell.font = Font(italic=True, color="595959")

    # 4. Ajuste visual
    _auto_adjust_columns(ws)

    # 5. Retornar el archivo
    response = HttpResponse(content_type="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")
    response["Content-Disposition"] = f"attachment; filename={filename}"
    wb.save(response)
    
    return response