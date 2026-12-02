from datetime import datetime
from django.contrib.auth import get_user_model
from django.core.exceptions import ValidationError as DjangoValidationError
from geoanemia_back.survey.models import Question  # Ajusta la ruta si es necesario
from geoanemia_back.survey.services.patient_sync_service import sync_patient_from_answers
User = get_user_model()

def get_or_update_patient_user(patient_data):
    """
    Busca al usuario por DNI.
    - Si NO existe: Lo crea.
    - Si existe: Actualiza sus datos (Nombres, fecha) si han cambiado.
    
    Finalmente, llama a `user.set_patient_identifier()` para asegurar que 
    el identificador (KEY) esté sincronizado con los datos actuales.
    """
    dni = patient_data.get("dni")
    if not dni: return None

    # Construir nombres para guardar en el modelo User
    first_name_full = " ".join(patient_data["names"])
    last_name_full = " ".join(patient_data["surnames"])
    full_name_combined = f"{first_name_full} {last_name_full}".strip()
    
    try:
        # Asumiendo formato YYYY-MM-DD del input date HTML
        dob = datetime.strptime(patient_data["birthdate"], "%Y-%m-%d").date()
    except (ValueError, TypeError):
        dob = None

    # Buscamos al usuario
    user = User.objects.filter(dni=dni).first()

    if not user:
        # CREAR NUEVO
        user = User(
            username=dni,
            email=None,
            first_name=first_name_full,
            last_name=last_name_full,
            dni=dni,
            birthdate=dob,
            user_type=User.UserType.PATIENT,
            is_active=True
        )
        user.set_unusable_password()
    else:
        # ACTUALIZAR EXISTENTE
        # Sobrescribimos los datos con lo que viene del formulario actual
        # Esto permite corregir errores tipográficos en el paciente
        user.first_name = first_name_full
        user.last_name = last_name_full
        user.birthdate = dob
    
    # --- PUNTO CLAVE ---
    # Delegamos la generación del ID al modelo. 
    # Le pasamos el nombre completo concatenado para que genere las siglas (AGCY...)
    # El método set_patient_identifier retornará True si cambió algo, pero aquí solo necesitamos guardar.
    user.set_patient_identifier(full_name=full_name_combined)
    
    user.save()
            
    return user


def update_answer_value(answer_instance, new_value):
    """
    Intenta actualizar y guardar una respuesta individual.
    Lanza DjangoValidationError si los datos no son válidos.
    Utilizado por el Serializer.update.
    """
    answer_instance.value = new_value
    answer_instance.full_clean() 
    answer_instance.save()


def sync_response_patient_data(form_response):
    """
    Se llama después de actualizar respuestas de un formulario existente.
    Vuelve a calcular quién es el paciente y actualiza sus datos si cambiaron.
    """
    # 1. Obtener respuestas frescas con los datos de configuración de pregunta
    answers = form_response.answers.select_related('question').all()
    
    # 2. Llamar al servicio de sincronización (Misma lógica que al crear)
    # Esto actualizará el nombre/apellido del paciente si se corrigió en el formulario
    patient_user = sync_patient_from_answers(answers)

    # 3. Verificar si cambió el identificador en el formulario
    if patient_user:
        current_identifier_on_form = form_response.identifier
        new_identifier = patient_user.patient_identifier
        
        # Si el identificador cambió (ej: corrigieron el DNI o el Apellido), actualizamos el form
        if current_identifier_on_form != new_identifier:
            form_response.identifier = new_identifier
            form_response.save(update_fields=['identifier'])
            return True
            
    return False