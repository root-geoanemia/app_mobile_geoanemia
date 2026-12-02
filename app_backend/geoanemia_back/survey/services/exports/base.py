from abc import ABC, abstractmethod
from typing import Any, List
from io import BytesIO

class IExportStrategy(ABC):
    """
    Interfaz base para todas las estrategias de exportación.
    Obliga a implementar el método 'generate'.
    """
    
    @abstractmethod
    def generate(self, filename: str, data: Any, questions: List[Any]) -> BytesIO:
        """
        Genera el archivo y lo retorna como un buffer en memoria (BytesIO).
        
        Args:
            filename: Nombre sugerido para el archivo.
            data: El QuerySet de respuestas (o None si es una plantilla).
            questions: Lista de objetos Question pre-cargados.
            
        Returns:
            BytesIO: El archivo en memoria listo para ser enviado o guardado.
        """
        pass