from django.core.exceptions import (
    ValidationError as DjangoValidationError,  # Renombrar para evitar conflicto
)
from django.utils.translation import gettext_lazy as _
from rest_framework import serializers
from rest_framework.exceptions import (
    ValidationError as DRFValidationError,  # DRF's ValidationError
)

from geoanemia_back.survey.models import Answer
from geoanemia_back.survey.models import Question
from geoanemia_back.survey.services.answer_validators import validate_answer_logic


class AnswerInputSerializer(serializers.ModelSerializer):
    # Usamos 'question_id' para la API, pero lo mapeamos al campo 'question' del modelo
    question_id = serializers.PrimaryKeyRelatedField(
        queryset=Question.objects.all(),
        source='question',
        write_only=True
    )
    
    class Meta:
        model = Answer
        fields = ["question_id", "value"]

    def validate(self, data):
        """
        Valida usando la lógica de servicios y convierte errores de Django a DRF.
        """
        question = data.get("question")
        value = data.get("value")

        # Creamos la instancia temporal
        temp_answer = Answer(question=question, value=value)

        try:
            # Llamamos a tu lógica central
            validate_answer_logic(temp_answer)
        
        except DjangoValidationError as e:
            # --- CORRECCIÓN DEL ERROR VACÍO ---
            # El error de Django suele venir como e.messages (lista) o e.message_dict (diccionario).
            # DRF espera un diccionario {campo: [lista_errores]}
            
            error_content = None

            if hasattr(e, 'message_dict') and e.message_dict:
                error_content = e.message_dict
            elif hasattr(e, 'messages'):
                # Asignamos el error al campo 'value' para que Postman sepa dónde ponerlo
                error_content = {"value": e.messages}
            else:
                error_content = {"value": [str(e)]}

            # Levantamos el error de DRF con el contenido limpio
            raise serializers.ValidationError(error_content)

        return data


# --- Serializer para Lectura (Read) ---
class AnswerSerializer(serializers.ModelSerializer):
    # Campos informativos para el frontend
    question_text = serializers.CharField(source="question.question_text", read_only=True)
    question_type = serializers.CharField(source="question.type_question", read_only=True)
    question_id = serializers.IntegerField(source="question.id", read_only=True)

    class Meta:
        model = Answer
        fields = [
            "id",
            "question_id",
            "question_text",
            "question_type",
            "value",
            "created",
            "modified",
        ]
        read_only_fields = ["id", "created", "modified"]