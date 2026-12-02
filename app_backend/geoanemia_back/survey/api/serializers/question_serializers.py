from rest_framework import serializers
from geoanemia_back.survey.models import Question
from geoanemia_back.survey.models import QuestionOption

class QuestionOptionSerializer(serializers.ModelSerializer):
    class Meta:
        model = QuestionOption
        fields = [
            "id",
            "option_text",
            "value",
            "is_default",
            "is_active",
            "order",
        ]
        read_only_fields = ["is_active", "order"]


# --- Serializer para Question ---
class QuestionSerializer(serializers.ModelSerializer):
    # Usamos SerializerMethodField para controlar manualmente cómo se serializan las opciones
    options = serializers.SerializerMethodField()

    class Meta:
        model = Question
        fields = [
            "id",
            "question_text",
            "is_required",
            "category",
            "type_question",
            
            # --- CAMPOS NUEVOS (RANGOS Y VALIDACIONES) ---
            "min_length",      # Reemplaza a size_text_type
            "max_length",      # Reemplaza a size_text_type
            "min_value",       # Reemplaza a size_number_type
            "max_value",       # Reemplaza a size_number_type
            "regex_validation",
            "regex_error_message",
            
            # --- CAMPOS NUEVOS (DEPENDENCIAS) ---
            "depends_on_question", # Enviará el ID de la pregunta padre
            "visible_if_option",   # Enviará el ID de la opción activadora
            
            # --- CAMPOS EXISTENTES ---
            "is_short_text",
            "is_integer",
            "is_decimal",
            "is_active",
            "order",
            "options",
        ]
        
        # Estos campos suelen ser de configuración, por lo que en muchos casos son read_only 
        # si este serializer es para que el Frontend "lea" el formulario.
        read_only_fields = [
            "is_active",
            "order",
            "min_length", "max_length",
            "min_value", "max_value",
            "is_short_text",
            "is_integer", "is_decimal",
            "regex_validation",
            "depends_on_question",
        ]

    def get_options(self, obj):
        """
        Retorna las opciones solo si el tipo de pregunta es 'lista'.
        Filtra solo las activas y las ordena.
        """
        if obj.type_question == "list":
            if "options" in getattr(obj, "_prefetched_objects_cache", {}):
                options = obj.options.all()  # Prefetch de la vista: activas y ordenadas
            else:
                options = obj.options.filter(is_active=True).order_by("order")
            return QuestionOptionSerializer(options, many=True).data
        return []

    def to_representation(self, instance):
        """
        Limpia la respuesta: Si la pregunta NO es de tipo lista, 
        elimina la clave 'options' del JSON para ahorrar ancho de banda y evitar confusión.
        """
        representation = super().to_representation(instance)
        
        if instance.type_question != "list":
            representation.pop("options", None)
            
        return representation