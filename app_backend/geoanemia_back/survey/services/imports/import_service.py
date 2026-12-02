from django.db import transaction
from django.contrib.auth import get_user_model
from geoanemia_back.survey.models import FormResponse, Answer
from geoanemia_back.survey.services.exports.utils import METADATA_SCHEMA
from .row_validator import RowValidator
from .readers import FileReaderFactory 

User = get_user_model()

def process_form_import(file_obj, file_format, form, nurse_user):
    print(f"\n========== INICIANDO IMPORTACIÓN ==========")
    
    reader = FileReaderFactory.get_strategy(file_format)
    raw_rows = reader.read(file_obj)
    
    if not raw_rows:
        return 0, [{"error": "El archivo está vacío o no se pudo leer."}]

    # Ordenamos las preguntas igual que en tu ViewSet para respetar la concatenación de nombres
    questions = list(form.questions.all().order_by('order'))

    # --- 1. MAPEO DINÁMICO DE PACIENTES ---
    # Diccionario de { 'username': PreguntaObj, 'first_name': PreguntaObj, ... }
    patient_mappings = {q.patient_field_mapping: q for q in questions if q.patient_field_mapping}
    
    dni_question = patient_mappings.get('username')
    if not dni_question:
        return 0, [{"error": "El formulario no tiene una pregunta mapeada a 'username'."}]

    dni_header = dni_question.question_text
    print(f"-> Columna detectada para DNI: '{dni_header}'")

    # --- 2. PRECARGA EN MEMORIA (Caché) ---
    valid_options_map = _build_options_cache(questions)
    
    dnis_in_file = [str(row.get(dni_header, "")).strip() for row in raw_rows if row.get(dni_header)]
    existing_patients = User.objects.filter(username__in=dnis_in_file)
    patients_cache = {user.username: user for user in existing_patients}

    # --- 3. VALIDACIÓN MASIVA ---
    validator = RowValidator(questions, valid_options_map, METADATA_SCHEMA)
    
    valid_data_to_insert = []
    error_rows = []

    for row_idx, row_dict in enumerate(raw_rows, start=1):
        is_valid, errors, cleaned_answers, cleaned_meta = validator.validate_row(row_idx, row_dict)
        
        if is_valid:
            valid_data_to_insert.append({"meta": cleaned_meta, "answers": cleaned_answers})
        else:
            row_dict["errores"] = " | ".join(errors)
            error_rows.append(row_dict)

    # --- 4. INSERCIÓN MASIVA ---
    if valid_data_to_insert:
        _execute_bulk_insert(valid_data_to_insert, form, nurse_user, patients_cache, patient_mappings)

    print("========== IMPORTACIÓN FINALIZADA ==========\n")
    return len(valid_data_to_insert), error_rows


# --- HELPERS PRIVADOS ---

def _build_options_cache(questions):
    options_cache = {}
    for q in questions:
        if q.type_question == 'list':
            active_options = q.options.filter(is_active=True).values_list('option_text', 'value')
            valid_set = set()
            for text, val in active_options:
                if text: valid_set.add(text.strip().lower())
                if val: valid_set.add(str(val).strip().lower())
            options_cache[q.id] = valid_set
    return options_cache


def _extract_patient_data_from_row(answers_dict, patient_mappings):
    """
    Versión optimizada en memoria de tu función 'sync_patient_from_answers'.
    """
    extracted_data = {
        "first_name_parts": [], "last_name_parts": [],
        "username": None, "birthdate": None, 
        "email": None, "document_type": None
    }

    for mapping, q_obj in patient_mappings.items():
        val = answers_dict.get(q_obj.id)
        if not val:
            continue
            
        val_str = str(val).strip()
        if mapping == "username":
            extracted_data["username"] = val_str
        elif mapping == "first_name":
            extracted_data["first_name_parts"].append(val_str)
        elif mapping == "last_name":
            extracted_data["last_name_parts"].append(val_str)
        elif mapping == "birthdate":
            extracted_data["birthdate"] = val_str
        elif mapping == "email":
            extracted_data["email"] = val_str
        elif mapping == "document_type":
             extracted_data["document_type"] = val_str

    extracted_data["final_first_name"] = " ".join(extracted_data["first_name_parts"]).strip()
    extracted_data["final_last_name"] = " ".join(extracted_data["last_name_parts"]).strip()

    return extracted_data


def _execute_bulk_insert(valid_data_list, form, nurse_user, patients_cache, patient_mappings):
    with transaction.atomic():
        
        # 1. SINCRONIZACIÓN MASIVA DE PACIENTES
        new_users_to_create = []
        for data in valid_data_list:
            # Extraemos la data del paciente replicando tu lógica original
            pat_data = _extract_patient_data_from_row(data["answers"], patient_mappings)
            dni = pat_data["username"]

            if dni and dni not in patients_cache:
                new_users_to_create.append(User(
                    username=dni,
                    user_type=User.UserType.PATIENT,
                    is_active=True,
                    first_name=pat_data["final_first_name"],
                    last_name=pat_data["final_last_name"],
                    birthdate=pat_data.get("birthdate") or None,
                    email=pat_data.get("email") or None
                ))
                patients_cache[dni] = True # Bloqueamos el DNI para no duplicar en el mismo Excel
                
        if new_users_to_create:
             created_users = User.objects.bulk_create(new_users_to_create)
             # Actualizamos la caché con los objetos reales de BD
             for user in created_users:
                 patients_cache[user.username] = user

        # 2. CREACIÓN MASIVA DE FORM RESPONSES
        responses_to_create = []
        dni_q_id = patient_mappings['username'].id
        
        for data in valid_data_list:
            dni = data["answers"].get(dni_q_id)
            patient = patients_cache.get(dni)
            
            # Ajuste de seguridad por si el objeto viene de la caché temporal
            if isinstance(patient, bool):
                patient = User.objects.get(username=dni)

            created_date = data["meta"].get('created_date')
            
            response_obj = FormResponse(
                form=form,
                user=nurse_user,
                patient=patient,
                identifier=getattr(patient, 'patient_identifier', None) if patient else None,
                status="submitted"
            )
            if created_date: 
                response_obj.created = created_date 
            responses_to_create.append(response_obj)
            
        created_responses = FormResponse.objects.bulk_create(responses_to_create)

        # 3. CREACIÓN MASIVA DE ANSWERS
        answers_to_create = []
        for response_obj, data in zip(created_responses, valid_data_list):
            for q_id, val in data["answers"].items():
                if val is not None:
                    answers_to_create.append(Answer(
                        form_response=response_obj,
                        question_id=q_id,
                        value=val
                    ))
                    
        Answer.objects.bulk_create(answers_to_create, batch_size=2000)