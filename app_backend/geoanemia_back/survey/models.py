import decimal
from django.db import transaction
from django.conf import settings
from django.core.exceptions import ValidationError
from django.db import models
from django.db.models import F, Max
from django.utils.translation import gettext_lazy as _
from geoanemia_back.survey.services.question_validators import validate_question_configuration
from geoanemia_back.survey.services.answer_validators import validate_answer_logic
from geoanemia_back.survey.services.option_validators import validate_option_config
from geoanemia_back.survey.services.option_normalization import normalize_option_data
from geoanemia_back.util.basemodel import BaseModel
from geoanemia_back.survey.services.ordering_service import (
    assign_next_available_order, 
    insert_at_position,
    reorder_sequence
)

class Form(BaseModel):
    name = models.CharField(
        max_length=255,
        verbose_name="Nombre del Formulario",
        null=True,
        blank=True,
        default=None,
    )
    description = models.TextField(
        verbose_name="Descripción",
        null=True,
        blank=True,
        default=None,
    )
    is_active = models.BooleanField(
        verbose_name="¿Activo?",
        null=True,
        blank=True,
        default=None,
    )

    class Meta:
        verbose_name = "Formulario"
        verbose_name_plural = "Formularios"

    def __str__(self):
        return self.name


class Question(BaseModel):
    CATEGORY_CHOICES = [
        ("Datos personales", "Datos personales"),
        ("Localización", "Localización"),
        ("Diagnóstico", "Diagnóstico"),
    ]

    TYPE_QUESTION_CHOICES = [
        ("list", "Lista de opciones"),  # Cambié el display para ser más descriptivo
        ("number", "Número"),
        ("text", "Texto libre"),
        ("date", "Fecha"),
        ("datetime", "Fecha y Hora"),
        ("calculated", "Calculado"),
        ("url", "URL"),
    ]

    PATIENT_FIELD_CHOICES = [
        (None, "--- No vincular con Paciente ---"),
        ("username", "DNI / Nro Documento (Identificador Único)"),
        ("first_name", "Nombres (Se concatenarán si hay varios)"),
        ("last_name", "Apellidos (Se concatenarán si hay varios)"),
        ("birthdate", "Fecha de Nacimiento"),
        ("email", "Correo Electrónico"),
        # ("document_type", "Tipo de Documento"), # Opcional si lo pides en el form
        ("location", "Distrito / Localización"),
    ]

    CALCULATION_CHOICES = [
        (None, "--- Sin cálculo ---"),
        ("AGE_IN_MONTHS", "Edad en meses (basado en F. Nacimiento)"),
        ("BMI", "IMC (Basado en Peso y Talla)"),
        ("ANEMIA_RISK", "Riesgo de Anemia (Algoritmo complejo)"),
    ]

    patient_field_mapping = models.CharField(
        max_length=50,
        choices=PATIENT_FIELD_CHOICES,
        verbose_name="Mapeo con Datos del Paciente",
        null=True, blank=True, default=None,
        help_text="Vincula esta pregunta a un campo del perfil del paciente."
    )

    form = models.ForeignKey(
        Form,
        on_delete=models.CASCADE,
        related_name="questions",
        verbose_name="Formulario",
        null=True,
        blank=True,
        default=None,
    )
    question_text = models.CharField(
        max_length=255,
        verbose_name="Pregunta",
        null=True,
        blank=True,
        default=None,
    )
    is_required = models.BooleanField(
        verbose_name="¿Es obligatoria?",
        null=True,
        blank=True,
        default=None,
    )
    category = models.CharField(
        max_length=50,
        choices=CATEGORY_CHOICES,
        verbose_name="Categoría",
        null=True,
        blank=True,
        default=None,
    )
    type_question = models.CharField(
        max_length=50,
        choices=TYPE_QUESTION_CHOICES,
        verbose_name="Tipo de pregunta",
        null=True,
        blank=True,
        default=None,
    )
    # Para TEXTO
    min_length = models.PositiveIntegerField(
        verbose_name="Longitud mínima (caracteres)",
        null=True, blank=True, default=0,
        help_text="Mínimo de caracteres requeridos."
    )
    max_length = models.PositiveIntegerField(
        verbose_name="Longitud máxima (caracteres)",
        null=True, blank=True, default=255, # Reemplaza a size_text_type
        help_text="Máximo de caracteres permitidos."
    )

    # Para NÚMEROS (Usamos Decimal para soportar enteros y decimales)
    min_value = models.PositiveIntegerField(
        verbose_name="Longitud numérico mínimo",
        #max_digits=20, decimal_places=4,
        null=True, blank=True,
        help_text="Longitud matemático mínimo permitido (Ej: 18)."
    )
    max_value = models.PositiveIntegerField(
        verbose_name="Longitud numérico máximo",
        #max_digits=20, decimal_places=4,
        null=True, blank=True,
        help_text="Longitud matemático máximo permitido (Ej: 120)."
    )
    is_short_text = models.BooleanField(
        verbose_name="¿Es texto corto?",
        null=True,
        blank=True,
        default=None,
    )
    is_integer = models.BooleanField(
        verbose_name="¿Es un número entero?",
        null=True,
        blank=True,
        default=None,
    )
    is_decimal = models.BooleanField(
        verbose_name="¿Es un número decimal?",
        null=True,
        blank=True,
        default=None,
    )
    regex_validation = models.CharField(
        max_length=255,
        verbose_name="Regex de validación",
        null=True, blank=True,
        help_text=r"Ej DNI: ^\d{8}$"
    )
    regex_error_message = models.CharField(
        max_length=255,
        verbose_name="Mensaje de error de Regex",
        null=True, blank=True,
        help_text="Ej: 'El DNI debe tener 8 dígitos'."
    )
    
    # Dependencias (Lógica Padre/Hijo)
    depends_on_question = models.ForeignKey(
        'self', 
        on_delete=models.SET_NULL,
        verbose_name="Depende de la pregunta",
        null=True, blank=True,
        related_name="dependent_questions"
    )
    visible_if_option = models.ForeignKey(
        'QuestionOption', 
        on_delete=models.SET_NULL,
        verbose_name="Visible si la respuesta es",
        null=True, blank=True,
        related_name="triggered_questions"
    )

    calculation_code = models.CharField(
        max_length=50,
        choices=CALCULATION_CHOICES,
        verbose_name="Algoritmo de Cálculo",
        null=True, blank=True,
        help_text="Si el tipo es 'Calculado', selecciona qué fórmula usar."
    )

    class Meta:
        ordering = ['order']
        verbose_name = "Pregunta"
        verbose_name_plural = "Preguntas"
        unique_together = (
            "form",
            "question_text",
        )  # Asegurarse que el texto de la pregunta sea único por formulario

    def __str__(self):
        # Asegúrate de usar question_text
        return f"{self.question_text} - {self.get_category_display()} ({self.get_type_question_display()})"

    def clean(self):
        """
        Validaciones de configuración de la pregunta.
        Delega la lógica compleja a un servicio de validación.
        """
        super().clean()
        
        # Toda la lógica compleja se movió aquí:
        validate_question_configuration(self)

    def save(self, *args, **kwargs):
        """
        Guarda la pregunta manejando reordenamiento inteligente.
        """
        is_new = self.pk is None
        
        # 1. SI ES UNA CREACIÓN NUEVA
        if is_new:
            if self.order is None or self.order == 0:
                # Caso A: Automático al final
                assign_next_available_order(self)
            else:
                # Caso B: Inserción forzada en un hueco (empuja el resto)
                insert_at_position(self)
        
        # 2. SI ES UNA ACTUALIZACIÓN (Edición)
        else:
            # Necesitamos saber cuál era el orden ANTES de este cambio
            # Buscamos en la BD el valor "viejo"
            old_instance = Question.objects.filter(pk=self.pk).first()
            
            if old_instance and old_instance.order != self.order:
                # ¡Hubo cambio de orden! Ejecutamos la lógica de movimiento
                reorder_sequence(self, old_instance.order)

        # 3. Guardado final
        super().save(*args, **kwargs)


class QuestionOption(BaseModel):
    question = models.ForeignKey(
        Question,
        on_delete=models.CASCADE,
        related_name="options",
        verbose_name="Pregunta",
        null=True,
        blank=True,
        default=None,
    )
    option_text = models.CharField(
        max_length=255,
        verbose_name="Opción",
        null=True,
        blank=True,
        default=None,
    )
    value = models.CharField(
        max_length=255,
        verbose_name="Valor",
        null=True,
        blank=True,
        default=None,
    )
    is_default = models.BooleanField(
        verbose_name="¿Es por defecto?",
        null=True,
        blank=True,
        default=None,
    )

    class Meta:
        verbose_name = "Opción de Pregunta"
        unique_together = (
            "question",
            "value",
        )  # Una opción debe ser única por pregunta en su valor
        ordering = ("order",)  # Ordena las opciones por el campo 'order' de BaseModel

    def __str__(self):
        # Asegúrate de usar option_text y question_text
        return f"{self.option_text} ({self.question.question_text})"

    def clean(self):
        """
        Validaciones de negocio.
        """
        super().clean()
        
        # 1. Primero normalizamos (para que la validación vea los datos finales)
        # Esto es importante: si el usuario puso solo "Valor", normalizamos para que
        # "Texto" también tenga datos, y así la validación "validate_text_and_value_content" pase.
        normalize_option_data(self)
        
        # 2. Luego validamos
        validate_option_config(self)

    def save(self, *args, **kwargs):
        """
        Guardado con normalización automática.
        """
        # 1. Normalización de datos (Auto-completado)
        normalize_option_data(self)
        
        # 2. Guardado estándar
        super().save(*args, **kwargs)


class FormResponse(BaseModel):
    """
    Representa una instancia completa de un formulario.
    Vincula a la Enfermera (autora) y al Paciente (sujeto).
    """
    STATUS_CHOICES = [
        ("draft", "Borrador"),
        ("submitted", "Enviado"),
        ("reviewed", "Revisado"),
        ("archived", "Archivado"),
    ]

    # 1. LA ENFERMERA (Quien escribe)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL, # Si se va la enfermera, queda el registro huérfano de autor
        related_name="filled_forms", # "Formularios llenados por mí"
        verbose_name="Registrado por (Enfermera o administrador)",
        null=True, blank=True,
        default=None,
    )

    # 2. EL PACIENTE (De quién se habla) [NUEVO CAMPO]
    patient = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL, # <--- ¡CLAVE! Si borran al paciente, el form SE QUEDA.
        related_name="medical_records", # "Mis historias clínicas"
        verbose_name="Paciente",
        null=True, blank=True,
        default=None,
        help_text="Usuario paciente al que pertenece esta información."
    )

    form = models.ForeignKey(
        Form,
        on_delete=models.CASCADE,
        related_name="form_responses",
        verbose_name="Formulario respondido",
    )

    # Mantenemos el identifier como respaldo textual (ej: el DNI histórico)
    identifier = models.CharField(
        max_length=255,
        verbose_name="Identificador (Snapshot)",
        null=True, blank=True, default=None,
    )

    status = models.CharField(
        max_length=50,
        choices=STATUS_CHOICES,
        default="submitted",
        verbose_name="Estado",
    )

    class Meta:
        verbose_name = "Respuesta de Formulario"
        verbose_name_plural = "Respuestas de Formularios"
        ordering = ["-created"]
        # Índices para búsquedas rápidas
        indexes = [
            models.Index(fields=["user"]),    # Buscar por enfermera
            models.Index(fields=["patient"]), # Buscar por paciente (RÁPIDO)
            models.Index(fields=["identifier"]),
        ]

    def __str__(self):
        nurse = self.user.email if self.user else "Anon"
        patient = self.patient.get_full_name() if self.patient else (self.identifier or "S/N")
        return f"Form {self.form.name}: {nurse} -> {patient}"


class Answer(BaseModel):
    """
    Representa la respuesta individual a una pregunta específica dentro de un FormResponse.
    """

    form_response = models.ForeignKey(
        FormResponse,
        on_delete=models.CASCADE,
        related_name="answers",
        verbose_name="Respuesta del Formulario",
    )
    question = models.ForeignKey(
        Question,
        on_delete=models.CASCADE,
        related_name="answers",
        verbose_name="Pregunta",
    )
    value = models.TextField(
        verbose_name="Valor de la Respuesta",
        blank=True,
        null=True,
    )

    # Puedes mantener o no selected_option, dependiendo de tu necesidad.
    # Si lo usas, la validación se vuelve un poco más compleja para asegurar consistencia.
    # Por ahora, nos centraremos en validar 'value' según 'question.type_question'.
    # selected_option = models.ForeignKey(
    #     QuestionOption,
    #     on_delete=models.SET_NULL,
    #     related_name='answers',
    #     verbose_name="Opción Seleccionada",
    #     blank=True,
    #     null=True
    # )

    class Meta:
        verbose_name = "Respuesta"
        unique_together = ("form_response", "question")

    def __str__(self):
        # Asegúrate de usar question_text, no 'question'
        return f"Resp. a '{self.question.question_text}': {self.value}"

    def clean(self):
        """
        Validaciones de la respuesta.
        Delega toda la lógica compleja al servicio `validate_answer_logic`.
        """
        super().clean()
        
        # Una sola línea hace todo el trabajo sucio:
        validate_answer_logic(self)


class FormImportTask(BaseModel):
    """
    Modelo de trazabilidad para la importación masiva asíncrona de respuestas.
    Registra el estado, los archivos físicos y las métricas de éxito/error.
    """
    
    class ImportStatus(models.TextChoices):
        PENDING = 'PENDING', 'Pendiente'
        PROCESSING = 'PROCESSING', 'Procesando'
        SUCCESS = 'SUCCESS', 'Éxito Total'
        PARTIAL_SUCCESS = 'PARTIAL_SUCCESS', 'Éxito Parcial (Con Errores)'
        FAILED = 'FAILED', 'Fallo Crítico'

    # --- RELACIONES ---
    form = models.ForeignKey(
        Form, 
        on_delete=models.CASCADE, 
        related_name="import_tasks",
        help_text="El formulario al que pertenecen estos datos."
    )
    uploader = models.ForeignKey(
        settings.AUTH_USER_MODEL, 
        on_delete=models.SET_NULL, 
        null=True, 
        related_name="form_imports",
        help_text="El usuario (Enfermera/Admin) que subió el archivo."
    )

    # --- ARCHIVOS FÍSICOS (Soporta AWS S3 nativamente) ---
    # upload_to organiza las carpetas por año y mes automáticamente
    original_file = models.FileField(
        upload_to='imports/original/%Y/%m/',
        help_text="El archivo original subido por el usuario (Excel/CSV/JSON)."
    )
    error_file = models.FileField(
        upload_to='imports/errors/%Y/%m/',
        null=True, 
        blank=True,
        help_text="El archivo generado con las filas que fallaron la validación."
    )

    # --- ESTADO Y TRAZABILIDAD ---
    status = models.CharField(
        max_length=20, 
        choices=ImportStatus.choices, 
        default=ImportStatus.PENDING
    )
    
    # Mensaje para fallos críticos (Ej: "El archivo estaba corrupto" o "Faltan cabeceras")
    error_message = models.TextField(null=True, blank=True)

    # --- MÉTRICAS (Para la tabla del Frontend que me mostraste) ---
    total_rows = models.IntegerField(default=0, help_text="Total de filas leídas.")
    successful_rows = models.IntegerField(default=0, help_text="Filas importadas correctamente.")
    failed_rows = models.IntegerField(default=0, help_text="Filas con errores de validación.")


    class Meta:
        ordering = ['created']
        verbose_name = "Tarea de Importación"
        verbose_name_plural = "Tareas de Importación"

    def __str__(self):
        return f"Importación {self.id} - {self.form.name} ({self.get_status_display()})"
    
    @property
    def has_errors(self):
        return self.failed_rows > 0 or self.status == self.ImportStatus.FAILED