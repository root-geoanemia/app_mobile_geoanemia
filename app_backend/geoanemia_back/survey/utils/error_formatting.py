
def format_nested_answer_errors(serializer_errors, initial_data):
    """
    Formatea errores anidados de DRF.
    Mapea la lista de errores con la lista de datos originales usando el índice posicional.
    """
    custom_errors = []

    # 1. Manejo de errores anidados en 'answers'
    if "answers" in serializer_errors:
        # Esto es una LISTA de diccionarios (uno por cada respuesta enviada)
        error_list = serializer_errors["answers"]
        # Estos son los datos crudos que envió el usuario
        raw_answers = initial_data.get("answers", []) if hasattr(initial_data, "get") else []
        if isinstance(error_list, dict):  # p.ej. {"non_field_errors": [...]}
            error_list = [error_list]

        # Iteramos con enumerate para tener el índice (0, 1, 2...)
        for index, error_dict in enumerate(error_list):
            
            # Si el diccionario está vacío {}, no hay error en esa respuesta -> Saltamos
            if not error_dict:
                continue

            # Error de la lista completa (no de un ítem): "Este campo es requerido.",
            # "Hay preguntas repetidas", etc. -> sin question_id.
            if not isinstance(error_dict, dict):
                custom_errors.append({
                    "field_name": "answers",
                    "question_id": None,
                    "error_msg": str(error_dict),
                })
                continue

            # Si hay contenido, hubo error.
            # A. Recuperamos el ID de la pregunta original usando el mismo índice
            try:
                # Usamos el índice para buscar en la data original
                q_id = raw_answers[index].get("question_id")
            except (IndexError, AttributeError, TypeError):
                # Por si la data original vino corrupta o faltan elementos
                q_id = None

            # B. Extraemos el mensaje de error limpio
            # error_dict suele ser: {'value': ['Error...']} o {'non_field_errors': ['...']}
            # Tomamos el primer mensaje de la primera clave que encontremos
            first_key = next(iter(error_dict)) # ej: 'value'
            messages = error_dict[first_key]
            
            # Si es lista (estándar DRF) sacamos el texto, si es string lo dejamos
            msg_text = messages[0] if isinstance(messages, list) else str(messages)

            custom_errors.append({
                "field_name": "answers",
                "question_id": q_id,
                "error_msg": msg_text
            })

    # 2. Manejo de otros errores (top-level) como 'form', 'user', etc.
    for field, messages in serializer_errors.items():
        if field != "answers":
            msg_text = messages[0] if isinstance(messages, list) else str(messages)
            custom_errors.append({
                "field_name": field,
                "question_id": None, # No aplica
                "error_msg": msg_text
            })

    return {"detail": custom_errors}