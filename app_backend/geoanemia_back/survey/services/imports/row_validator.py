from django.core.exceptions import ValidationError as DjangoValidationError

# Importamos tus validadores puros (ajusta la ruta según donde los tengas definidos)
from geoanemia_back.survey.services.answer_validators import (
    validate_number_answer,
    validate_text_answer,
    validate_date_answer,
    validate_datetime_answer,
    validate_url_answer
)

class RowValidator:
    """
    Validador en memoria para filas de importación masiva.
    Usa caché O(1) para listas y reutiliza validadores puros para el resto.
    """
    
    def __init__(self, questions, valid_options_map, metadata_schema):
        """
        Args:
            questions: Lista de objetos Question del formulario.
            valid_options_map: Diccionario {question_id: set(['opcion 1', 'opcion 2'])}
            metadata_schema: El diccionario de columnas fijas (DNI, Fecha, etc.)
        """
        self.questions = questions
        self.valid_options_map = valid_options_map
        self.metadata_schema = metadata_schema
        
        # Mapeamos tus validadores exactos al tipo de pregunta
        self.validators_map = {
            "number": validate_number_answer,
            "text": validate_text_answer,
            "date": validate_date_answer,
            "datetime": validate_datetime_answer,
            "url": validate_url_answer,
            # "list" no está aquí porque lo validamos con el mapa en memoria
        }

    def validate_row(self, row_index, row_dict):
        """
        Valida una fila completa leída del Excel/CSV.
        Retorna: (is_valid: bool, errors: list, cleaned_data: dict, metadata_data: dict)
        """
        errors = []
        cleaned_answers = {}
        cleaned_metadata = {}

        # 1. VALIDAR METADATOS FIJOS (Ej: DNI, Fecha Registro)
        for meta_key, meta_config in self.metadata_schema.items():
            header_name = meta_config['header']
            raw_value = row_dict.get(header_name)
            
            # Limpieza básica
            val = str(raw_value).strip() if raw_value is not None else ""
            
            # TODO: Aquí podríamos agregar lógica específica de metadatos 
            # (ej: validar que el DNI tenga 8 dígitos), pero por ahora 
            # solo verificamos que los obligatorios no estén vacíos.
            if not val and meta_key == 'patient_identifier':
                 errors.append(f"Columna '{header_name}': Es obligatoria.")
            
            cleaned_metadata[meta_key] = val

        # 2. VALIDAR PREGUNTAS DINÁMICAS
        for q in self.questions:
            # Buscamos la respuesta usando el texto de la pregunta como llave (Header del Excel)
            header_name = q.question_text
            raw_value = row_dict.get(header_name)
            
            # Limpieza de espacios y nulos
            val = str(raw_value).strip() if raw_value is not None else ""

            # A. Validar Obligatoriedad
            if q.is_required and not val:
                errors.append(f"Pregunta '{header_name[:15]}...': Es obligatoria.")
                continue
            
            if not val:
                cleaned_answers[q.id] = None
                continue

            # B. Validación de LISTA (Ultrarrápida en memoria O(1))
            if q.type_question == 'list':
                valid_options = self.valid_options_map.get(q.id, set())
                # Comparamos en minúsculas para evitar errores si el usuario escribió "Si" o "SI"
                if val.lower() not in valid_options:
                    errors.append(f"Pregunta '{header_name[:15]}...': La opción '{val}' no es válida.")
                else:
                    cleaned_answers[q.id] = val
                continue

            # C. Validación REUTILIZANDO TU LÓGICA (Número, Texto, Fechas)
            validator_func = self.validators_map.get(q.type_question)
            if validator_func:
                try:
                    # Llamamos a tu función idéntica a la que usa la web
                    validator_func(q, val)
                    cleaned_answers[q.id] = val
                except DjangoValidationError as e:
                    # Capturamos tus errores exactos (ej: "El número debe tener 8 dígitos")
                    error_msg = e.messages[0] if hasattr(e, 'messages') else str(e)
                    errors.append(f"Pregunta '{header_name[:15]}...': {error_msg}")
            else:
                # Si es un tipo de pregunta sin validador estricto, pasa directo
                cleaned_answers[q.id] = val

        is_valid = len(errors) == 0
        return is_valid, errors, cleaned_answers, cleaned_metadata