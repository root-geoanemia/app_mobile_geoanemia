import csv
import json
import polars as pl
import io
from io import BytesIO
from typing import Any, List
from django.db.models.query import QuerySet

import openpyxl
from openpyxl.worksheet.datavalidation import DataValidation
from openpyxl.utils import get_column_letter
from openpyxl.styles import Font, Alignment, PatternFill

from .base import IExportStrategy

from geoanemia_back.survey.services.excel_row_builder import build_excel_row
from .utils import METADATA_SCHEMA


class ExcelTemplateStrategy(IExportStrategy):
    """Estrategia para generar plantillas complejas en Excel (con Desplegables y Estilos)."""
    
    def generate(self, filename: str, data: Any, questions: List[Any]) -> BytesIO:
        wb = openpyxl.Workbook()
        ws = wb.active
        ws.title = "Plantilla Importacion"

        headers = []
        help_row = []

        # --- 1. CARGAR METADATOS FIJOS ---
        for key, meta in METADATA_SCHEMA.items():
            headers.append(meta['header'])
            help_row.append(meta.get('help_text', ''))

        # Guardamos cuántas columnas fijas tenemos para no sobreescribirlas con las validaciones
        offset = len(headers)

        # --- 2. CARGAR PREGUNTAS DINÁMICAS ---
        # start=offset + 1 asegura que las validaciones de Excel (desplegables) 
        # caigan en la columna correcta y no pisen los metadatos.
        for col_idx, q in enumerate(questions, start=offset + 1):
            headers.append(q.question_text or "Pregunta Sin Nombre")

            help_text = f"({q.get_type_question_display()})"
            if q.is_required:
                help_text += " *Obligatorio"
            help_row.append(help_text)

            # Validaciones de listas desplegables (Tu lógica actual se mantiene intacta)
            if q.type_question == 'list':
                options = [opt.option_text for opt in q.options.all() if opt.is_active]
                if options:
                    options_str = '"' + ','.join(options) + '"'
                    if len(options_str) <= 255:
                        dv = DataValidation(type="list", formula1=options_str, allow_blank=not q.is_required)
                        dv.error = 'Tu respuesta no está en la lista'
                        dv.errorTitle = 'Respuesta Inválida'
                        ws.add_data_validation(dv)
                        col_letter = get_column_letter(col_idx)
                        dv.add(f'{col_letter}3:{col_letter}1000')

        ws.append(headers)
        ws.append(help_row)

        # --- 3. ESTILOS VISUALES ---
        # (Tu código actual de Font, Alignment, PatternFill y auto_adjust_columns va aquí sin cambios)
        for cell in ws[1]:
            cell.font = Font(bold=True, color="FFFFFF")
            cell.fill = PatternFill(start_color="4F81BD", end_color="4F81BD", fill_type="solid")
            cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)

        for cell in ws[2]:
            cell.font = Font(italic=True, color="595959")

        for col in ws.columns:
            max_len = 0
            column = col[0].column_letter
            for cell in col:
                if cell.value:
                    max_len = max(max_len, len(str(cell.value)))
            ws.column_dimensions[column].width = min(max(max_len + 2, 10), 60)

        buffer = BytesIO()
        wb.save(buffer)
        buffer.seek(0)
        return buffer


class PlainTemplateStrategy(IExportStrategy):
    """Estrategia para generar plantillas simples (CSV, JSON). Solo cabeceras y guías."""
    
    def __init__(self, format: str):
        self.format = format

    def generate(self, filename: str, data: Any, questions: List[Any]) -> BytesIO:
        buffer = BytesIO()

        # Armar listas dinámicamente combinando el esquema + las preguntas
        meta_headers = [meta['header'] for meta in METADATA_SCHEMA.values()]
        q_headers = [q.question_text or "Pregunta" for q in questions]
        all_headers = meta_headers + q_headers

        if self.format == 'csv':
            import io, csv
            string_buffer = io.StringIO()
            writer = csv.writer(string_buffer)
            
            meta_help = [meta.get('help_text', '') for meta in METADATA_SCHEMA.values()]
            q_help = [f"({q.get_type_question_display()})" + (" *Obligatorio" if q.is_required else "") for q in questions]
            all_help = meta_help + q_help
            
            writer.writerow(all_headers)
            writer.writerow(all_help)
            
            buffer.write(string_buffer.getvalue().encode('utf-8-sig'))
            
        elif self.format == 'json':
            import json
            # JSON solo necesita las llaves (headers)
            template_obj = { header: "" for header in all_headers }
            json_str = json.dumps([template_obj], ensure_ascii=False, indent=4)
            buffer.write(json_str.encode('utf-8'))
            
        buffer.seek(0)
        return buffer


class DataExportStrategy(IExportStrategy):
    """
    Estrategia de alto rendimiento para exportar datos reales.
    Utiliza Polars para procesar los datos y convertirlos a Excel, CSV o JSON.
    """
    
    def __init__(self, format: str):
        self.format = format

    def generate(self, filename: str, data: Any, questions: List[Any]) -> BytesIO:
        buffer = BytesIO()

        if not isinstance(data, QuerySet) and not isinstance(data, list):
            raise ValueError("Los datos deben ser un QuerySet o una Lista.")

        # --- 1. CONFIGURACIÓN INICIAL (Igual que tu código original) ---
        special_q_ids = {
            'dni': next((q.id for q in questions if q.patient_field_mapping == "username"), None),
            'age': [q.id for q in questions if q.calculation_code == "AGE_IN_MONTHS" or q.patient_field_mapping == "age_month"]
        }
        question_ids = [q.id for q in questions]

        # --- 2. ENCABEZADOS ---
        static_headers = ["ID", "Fecha Registro", "Formulario", "Enfermera", "Identificador Paciente"]
        dynamic_headers = [q.question_text or "Pregunta" for q in questions]
        all_headers = static_headers + dynamic_headers

        # --- 3. CONVERSIÓN A DICCIONARIOS (Preparación para Polars) ---
        # Polars necesita una lista de diccionarios para crear un DataFrame eficiente
        records = []
        for response in data:
            # Reutilizamos tu builder, pero lo convertimos a un dict alineado con los headers
            row_values = build_excel_row(response, question_ids, special_q_ids)
            
            record = {}
            for i, header_name in enumerate(all_headers):
                # Evitamos que el nombre de la columna se repita (Polars odia columnas duplicadas)
                # Si tienes dos preguntas que se llaman "Edad", esto lo previene:
                safe_header = f"{header_name}_{i}" if header_name in record else header_name
                record[safe_header] = row_values[i] if i < len(row_values) else ""
                
            records.append(record)

        # Si no hay datos, creamos un DataFrame vacío pero con las columnas correctas
        if not records:
            df = pl.DataFrame({header: [] for header in all_headers})
        else:
            # --- 4. LA MAGIA DE POLARS ---
            df = pl.DataFrame(records)

        # --- 5. EXPORTACIÓN SEGÚN FORMATO ---
        if self.format == 'csv':
             # utf8-lossy es seguro. Usar write_csv al buffer en Python a veces requiere un workaround temporal en disco, 
             # pero Polars > 0.19 soporta escribir a BytesIO si lo tratamos como bytes.
            df.write_csv(buffer, separator=",", include_header=True)
            
        elif self.format == 'excel':
            # xlsxwriter es el motor que Polars usa bajo el capó para generar Excel rápido
            df.write_excel(workbook=buffer, autofilter=True) 
            
        elif self.format == 'json':
            df.write_json(buffer, row_oriented=True)

        buffer.seek(0)
        return buffer