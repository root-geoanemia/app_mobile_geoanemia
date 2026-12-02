from .strategies import ExcelTemplateStrategy, PlainTemplateStrategy, DataExportStrategy
from .base import IExportStrategy

class ExportFactory:
    """
    Fábrica inteligente que enruta la petición al motor adecuado.
    """
    
    @staticmethod
    def get_strategy(export_type: str, file_format: str) -> IExportStrategy:
        
        # 1. RUTA DE PLANTILLAS
        if export_type == "template":
            if file_format == "excel":
                # Requiere OpenPyXL para los desplegables
                return ExcelTemplateStrategy()
            elif file_format in ["csv", "json", "xml"]:
                # Son texto plano, usan una estrategia simple
                return PlainTemplateStrategy(format=file_format)
                
        # 2. RUTA DE DATOS MASIVOS
        elif export_type == "data":
            if file_format in ["excel", "csv", "json"]:
                # Polars puede manejar todos estos formatos a alta velocidad en la misma clase
                return DataExportStrategy(format=file_format)
                
        # 3. MANEJO DE ERRORES
        raise ValueError(f"Combinación no soportada: {export_type} en formato {file_format}")