import csv
import json
import io
import openpyxl
import datetime
from abc import ABC, abstractmethod
from typing import List, Dict, Any

class IFileReaderStrategy(ABC):
    """Interfaz base para leer archivos importados."""
    @abstractmethod
    def read(self, file_obj) -> List[Dict[str, Any]]:
        pass

def _normalize_cell(val):
    """
    Normaliza valores numéricos leídos por openpyxl.
    Si es float con parte decimal = 0 (ej: 70099798.0), lo convierte a int.
    Si tiene decimales reales (ej: 70099798.5), lo deja como está.
    """
    if isinstance(val, float) and val == int(val):
        return int(val)
    return val


def _is_help_row(row, row_index):
    """
    Heurística inteligente: Detecta si la Fila 2 es realmente texto de ayuda
    o si el usuario escribió sus datos ahí sobrescribiendo la plantilla.
    """
    if row_index != 2:
        return False
        
    valid_cells = [c for c in row if c is not None and str(c).strip() != ""]
    if not valid_cells:
        return False
        
    # Si detectamos tipos de datos puros (Fechas o Números nativos de Excel), son DATOS
    if any(isinstance(c, (datetime.datetime, datetime.date, int, float)) for c in valid_cells):
        return False
        
    # Si detectamos los textos que nosotros generamos en la plantilla, es AYUDA
    textos = [str(c) for c in valid_cells]
    if any('*Obligatorio' in t or '(Ej:' in t for t in textos):
        return True
        
    # Si todo es string pero no tiene formato de ayuda, asumimos que son DATOS
    return False


class ExcelReaderStrategy(IFileReaderStrategy):
    def read(self, file_obj) -> List[Dict[str, Any]]:
        print("[Reader] Estrategia EXCEL seleccionada.")
        file_obj.seek(0)
        
        wb = openpyxl.load_workbook(file_obj, read_only=True, data_only=True)
        ws = wb.active
        
        rows = ws.iter_rows(values_only=True)
        
        headers = next(rows, None)
        if not headers:
            return []
            
        data = []
        # Leemos desde la Fila 2 en adelante
        for i, row in enumerate(rows, start=2):
            if all(cell is None or str(cell).strip() == "" for cell in row):
                continue
                
            if _is_help_row(row, i):
                print("[Reader] Fila 2 detectada como TEXTO DE AYUDA (Omitida).")
                continue
                
            print(f"[Reader] Fila {i} detectada como DATOS. Procesando...")
            row_dict = {}
            for j, header_name in enumerate(headers):
                if header_name:
                    val = _normalize_cell(row[j]) if j < len(row) else None
                    row_dict[str(header_name).strip()] = val
            data.append(row_dict)

        return data


class CSVReaderStrategy(IFileReaderStrategy):
    def read(self, file_obj) -> List[Dict[str, Any]]:
        print("[Reader] Estrategia CSV seleccionada.")
        file_obj.seek(0)
        
        decoded_file = io.TextIOWrapper(file_obj, encoding='utf-8-sig')
        reader = csv.reader(decoded_file)
        
        headers = next(reader, None)
        if not headers:
            return []
            
        data = []
        for i, row in enumerate(reader, start=2):
            if not any(row): 
                continue
                
            if _is_help_row(row, i):
                print("[Reader] Fila 2 detectada como TEXTO DE AYUDA (Omitida).")
                continue
                
            print(f"[Reader] Fila {i} detectada como DATOS. Procesando...")
            row_dict = {}
            for j, header_name in enumerate(headers):
                if header_name:
                    val = row[j] if j < len(row) else None
                    row_dict[str(header_name).strip()] = val
            data.append(row_dict)
            
        return data


class JSONReaderStrategy(IFileReaderStrategy):
    def read(self, file_obj) -> List[Dict[str, Any]]:
        print("[Reader] Estrategia JSON seleccionada.")
        file_obj.seek(0)
        data = json.load(file_obj)
        if not isinstance(data, list):
            raise ValueError("El archivo JSON debe ser una lista de objetos (Array).")
        return data


class FileReaderFactory:
    @staticmethod
    def get_strategy(file_format: str) -> IFileReaderStrategy:
        formato = file_format.lower().replace('.', '')
        if formato in ['xlsx', 'xls', 'excel']:
            return ExcelReaderStrategy()
        elif formato == 'csv':
            return CSVReaderStrategy()
        elif formato == 'json':
            return JSONReaderStrategy()
        raise ValueError(f"Formato no soportado: {file_format}")