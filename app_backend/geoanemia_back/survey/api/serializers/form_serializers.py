from datetime import date
from rest_framework import serializers
from rest_framework.exceptions import (
    ValidationError as DRFValidationError,  # DRF's ValidationError
)

from geoanemia_back.survey.models import Form
from geoanemia_back.survey.models import FormResponse
from geoanemia_back.survey.services.form_response_service import (
    create_full_form_response, 
    update_full_form_response
)
from geoanemia_back.survey.utils.error_formatting import format_nested_answer_errors
from geoanemia_back.survey.api.serializers.question_serializers import QuestionSerializer
from geoanemia_back.survey.api.serializers.answer_serializers import AnswerSerializer, AnswerInputSerializer

# --- Serializer para Form ---
class FormSerializer(serializers.ModelSerializer):
    # Incluye todas las preguntas asociadas al formulario
    # Usa un MethodField para aplicar un orden específico o filtrado si es necesario
    questions = serializers.SerializerMethodField()

    class Meta:
        model = Form
        fields = [
            "id",
            "name",
            "description",
            "is_active",
            "order",
            "questions",
        ]
        # Optional: Make sure these fields are read-only if they shouldn't be modified via this serializer
        read_only_fields = ["is_active", "order"]

    def get_questions(self, obj):
        # Preguntas activas ordenadas. Si la vista ya hizo el Prefetch (mismo filtro
        # y orden, ver FormViewSet.get_queryset) se reutiliza y evitamos N+1.
        if "questions" in getattr(obj, "_prefetched_objects_cache", {}):
            questions_queryset = obj.questions.all()
        else:
            questions_queryset = obj.questions.filter(is_active=True).order_by("order")
        return QuestionSerializer(
            questions_queryset,
            many=True,
            context=self.context,
        ).data

class FormFirstSerializer(FormSerializer):
    """Misma representación que FormSerializer (se mantiene el nombre por compatibilidad)."""


class FormResponseSerializer(serializers.ModelSerializer):
    form = serializers.PrimaryKeyRelatedField(
        queryset=Form.objects.all(),
        help_text="ID del formulario."
    )
    answers = AnswerInputSerializer(
        many=True,
        write_only=True
    )

    class Meta:
        model = FormResponse
        fields = [
            "id", "identifier", "form", "status", "user", 
            "answers", "is_active", "order", "created", "modified"
        ]
        read_only_fields = ["id", "is_active", "order", "created", "modified", "user", "identifier"]

    def validate_answers(self, answers):
        seen = set()
        for item in answers:
            q_id = item["question"].id
            if q_id in seen:
                raise serializers.ValidationError(
                    f"La pregunta {q_id} está repetida en 'answers'.",
                )
            seen.add(q_id)
        return answers

    def is_valid(self, *, raise_exception=False):
        valid = super().is_valid(raise_exception=False)
        if not valid:
            # Aquí pasamos self.errors (estructura anidada) y self.initial_data (tu JSON original)
            self._errors = format_nested_answer_errors(self.errors, self.initial_data)
            
            if raise_exception:
                raise DRFValidationError(self._errors)
        return valid

    def create(self, validated_data):
        """
        Delega toda la lógica de creación al servicio.
        """
        answers_data = validated_data.pop("answers", [])
        form_instance = validated_data.get("form")
        nurse_user = self.context.get("request").user
        
        return create_full_form_response(
            nurse_user=nurse_user,
            form_instance=form_instance,
            answers_data=answers_data,
            validated_data=validated_data
        )

    def update(self, instance, validated_data):
        """
        Delega toda la lógica de actualización al servicio.
        """
        answers_data = validated_data.pop("answers", [])
        
        return update_full_form_response(
            instance=instance,
            answers_data=answers_data,
            validated_data=validated_data
        )
    


# Serializer for FormResponse, including nested answers for detail view
class FormResponseDetailSerializer(serializers.ModelSerializer):
    # Serializamos las respuestas manualmente para controlar el orden y la optimización
    answers = serializers.SerializerMethodField()
    
    # Campos aplanados (Flattened)
    form_name = serializers.CharField(source="form.name", read_only=True)
    user_email = serializers.CharField(source="user.email", read_only=True)

    class Meta:
        model = FormResponse
        fields = [
            "id",
            "user",
            "user_email",
            "form",
            "form_name",
            "identifier",
            "status",
            "created",
            "modified",
            "answers",
        ]
        read_only_fields = ["id", "user", "created", "modified"]

    def get_answers(self, obj):
        """
        Obtiene las respuestas optimizadas.
        """
        # OPTIMIZACIÓN CRÍTICA: .select_related('question')
        # Esto le dice a Django: "Trae los datos de la Pregunta (Texto, Tipo) EN LA MISMA CONSULTA 
        # que la Respuesta". Evitamos hacer una consulta extra por cada respuesta.
        qs = obj.answers.select_related('question')
        
        # ORDENAMIENTO LÓGICO:
        # Es mejor ordenar por el 'order' que definiste en el Admin, no por el ID de creación.
        # Si dos preguntas tienen el mismo orden, desempatamos por ID.
        ordered_answers = qs.order_by("question__order", "question__id")
        
        return AnswerSerializer(ordered_answers, many=True).data


# Serializer for listing FormResponses (without nested answers for performance)
class FormResponseListSerializer(serializers.ModelSerializer):
    # Campos visuales
    form_name = serializers.CharField(source="form.name", read_only=True)
    user_email = serializers.CharField(source="user.email", read_only=True)
    
    # Campos calculados dinámicos
    dni = serializers.SerializerMethodField()
    birthdate = serializers.SerializerMethodField()
    age_month = serializers.SerializerMethodField()
    pacient_name = serializers.SerializerMethodField()

    class Meta:
        model = FormResponse
        fields = [
            "id", "user", "user_email", "form", "form_name", 
            "identifier", "status", "created", "modified", 
            "dni", "birthdate", "age_month", "pacient_name"
        ]
        read_only_fields = ["id", "user", "created", "modified"]

    # --- HELPERS INTERNOS (Búsqueda por Mapeo) ---

    def _get_value_by_mapping(self, obj, mapping_key):
        """
        Busca el valor de una respuesta basándose en el mapeo semántico de la pregunta.
        Retorna el primer valor encontrado.
        """
        # Iteramos sobre obj.answers.all() (debe estar pre-cargado con prefetch_related)
        for ans in obj.answers.all():
            # Verificamos que la respuesta tenga pregunta y que el mapeo coincida
            if ans.question and ans.question.patient_field_mapping == mapping_key:
                return ans.value
        return None

    def _get_concatenated_name(self, obj):
        """
        Busca todas las partes del nombre (first_name y last_name),
        las ordena por el orden visual de la pregunta y las une.
        """
        # 1. Obtenemos las respuestas que tienen mapeo de nombre
        # Es vital ordenar por 'ans.question.order' para que "Primer Nombre" salga antes que "Segundo Nombre"
        relevant_answers = [
            ans for ans in obj.answers.all()
            if ans.question and ans.question.patient_field_mapping in ["first_name", "last_name"]
        ]
        
        # 2. Ordenamos en Python (rápido para pocas respuestas) usando el orden de la pregunta
        # Si ans.question.order es None, usamos 0 como fallback
        relevant_answers.sort(key=lambda x: x.question.order or 0)

        # 3. Extraemos valores y limpiamos espacios
        parts = []
        for ans in relevant_answers:
            if ans.value and str(ans.value).strip():
                parts.append(str(ans.value).strip())

        return " ".join(parts) if parts else "Sin Nombre"

    # --- IMPLEMENTACIÓN DE CAMPOS ---

    def get_dni(self, obj):
        # Buscamos la pregunta mapeada como 'username' (DNI/Identificador)
        return self._get_value_by_mapping(obj, "username")

    def get_birthdate(self, obj):
        # Buscamos la pregunta mapeada como 'birthdate'
        return self._get_value_by_mapping(obj, "birthdate")

    def get_age_month(self, obj):
        """
        Calcula la edad en meses basándose en la fecha obtenida dinámicamente.
        """
        birth_str = self.get_birthdate(obj) # Reutilizamos el método interno
        if not birth_str:
            return None

        try:
            today = date.today()
            # Intentamos parsear YYYY-MM-DD
            y, m, d = map(int, str(birth_str).split('-'))
            born = date(y, m, d)
            
            # Cálculo matemático de meses
            months = (today.year - born.year) * 12 + (today.month - born.month)
            if today.day < born.day:
                months -= 1
            
            return f"{months} meses"
        except (ValueError, AttributeError, TypeError):
            # Captura errores si la fecha no tiene formato correcto o es basura
            return None

    def get_pacient_name(self, obj):
        return self._get_concatenated_name(obj)