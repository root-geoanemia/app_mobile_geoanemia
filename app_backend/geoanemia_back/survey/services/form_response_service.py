from django.db import transaction
from django.core.exceptions import ValidationError as DjangoValidationError
from rest_framework.exceptions import ValidationError as DRFValidationError

from geoanemia_back.survey.models import FormResponse, Answer, Question
from geoanemia_back.survey.services.patient_processing import (
    update_answer_value,
    sync_response_patient_data
)
from geoanemia_back.survey.services.patient_sync_service import sync_patient_from_answers

def create_full_form_response(*, nurse_user, form_instance, answers_data, validated_data):
    """
    Orquesta la creación:
    1. Guarda Formulario y Respuestas (Bulk Create).
    2. Ejecuta la Sincronización de Paciente (Detecta DNI y actualiza User).
    3. Vincula el Paciente al Formulario.
    """
    # 1. Preparar datos base
    validated_data["user"] = nurse_user # El autor es la enfermera
    validated_data["form"] = form_instance
    validated_data["status"] = "submitted" # O el estado que corresponda

    try:
        with transaction.atomic():
            # A. Crear la cabecera (FormResponse)
            form_response = FormResponse.objects.create(**validated_data)
            
            # B. Preparar y Guardar Respuestas (Bulk Create para rendimiento)
            answers_to_create = []
            for ans_item in answers_data:
                answers_to_create.append(Answer(
                    form_response=form_response,
                    question=ans_item['question'],
                    value=ans_item.get('value')
                ))
            
            # Guardamos todas las respuestas de una sola vez en BD
            Answer.objects.bulk_create(answers_to_create)

            # C. MAGIA: Sincronizar Paciente usando las respuestas ya guardadas
            # Necesitamos recargar las respuestas con la info de la pregunta (mapping)
            # select_related('question') es vital aquí para evitar N+1
            saved_answers = form_response.answers.select_related('question').all()
            
            # El servicio busca questions con mapping='username', 'first_name', etc.
            # Crea o actualiza al paciente y nos devuelve el objeto User
            patient_user = sync_patient_from_answers(saved_answers)

            # D. Actualizar el FormResponse con la identidad del paciente
            if patient_user:
                # Guardamos el identificador generado (Ej: PEREZ-JUAN-7009...)
                form_response.identifier = patient_user.patient_identifier
                
                # Vinculación Relacional (¡NUEVO!)
                form_response.patient = patient_user 
                
                # Guardamos ambos cambios
                form_response.save(update_fields=["identifier", "patient"])

            return form_response

    except DjangoValidationError as e:
        import traceback
        traceback.print_exc()
        raise DRFValidationError({"detail": str(e)})


def update_full_form_response(*, instance, answers_data, validated_data):
    """
    Orquesta la actualización:
    1. Actualiza campos del encabezado.
    2. Actualiza o crea respuestas individuales.
    3. Resincroniza datos del paciente.
    """
    # 1. Actualizar campos directos
    for attr, value in validated_data.items():
        setattr(instance, attr, value)
    instance.save()

    try:
        with transaction.atomic():
            submitted_q_ids = [a['question'].id for a in answers_data]
            
            # Optimización: traer respuestas existentes en memoria
            current_answers = {
                ans.question_id: ans 
                for ans in instance.answers.filter(question_id__in=submitted_q_ids)
            }

            for ans_item in answers_data:
                question_obj = ans_item['question']
                val = ans_item.get('value')
                q_id = question_obj.id

                # A. Actualizar existente
                if q_id in current_answers:
                    answer_obj = current_answers[q_id]
                    if answer_obj.value != val:
                        update_answer_value(answer_obj, val)
                
                # B. Crear nueva
                else:
                    Answer.objects.create(
                        form_response=instance,
                        question=question_obj,
                        value=val
                    )

            # 3. Sincronizar (Si cambió el DNI, recalcular identifier)
            sync_response_patient_data(instance)
            
            return instance

    except DjangoValidationError as e:
        # Mapeo de errores específico para saber qué pregunta falló es difícil aquí
        # porque DjangoValidationError puede venir de cualquier lado.
        # Intentamos extraer mensaje limpio.
        msg = str(e)
        if hasattr(e, 'message_dict'):
            msg = list(e.message_dict.values())[0][0]
        
        raise DRFValidationError({"detail": msg})