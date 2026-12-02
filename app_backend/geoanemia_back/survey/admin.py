from django.contrib import admin
from django.core.exceptions import ValidationError
from django.utils.translation import gettext_lazy as _
from django.db import transaction
from geoanemia_back.survey.models import Answer
from geoanemia_back.survey.models import Form, FormImportTask
from geoanemia_back.survey.models import FormResponse
from geoanemia_back.survey.models import Question
from geoanemia_back.survey.models import QuestionOption
from geoanemia_back.users.models import User

import openpyxl
from openpyxl.styles import Font, Alignment
from openpyxl.utils import get_column_letter
from datetime import date
from django.http import HttpResponse
from geoanemia_back.survey.services.question_validators import validate_question_options_consistency
from geoanemia_back.survey.services.option_normalization import normalize_option_data



@admin.register(Form)
class FormAdmin(admin.ModelAdmin):
    list_display = ("name", "is_active", "created", "modified")
    list_filter = ("is_active",)
    search_fields = ("name", "description")
    date_hierarchy = "created"  # Permite navegar por fecha de creación

    # Permite añadir preguntas directamente desde el formulario del Formulario (inline)
    inlines = []  # Se definirá abajo con QuestionInline

class QuestionOptionInline(admin.TabularInline):
    model = QuestionOption
    extra = 0 # Cambiado a 0 para no ensuciar la vista si ya hay opciones
    min_num = 0
    fields = ("option_text", "value", "is_default", "is_active", "order")
    fk_name = "question"
    classes = ("collapse",) # Opcional: permite colapsar la tabla de opciones

class QuestionInline(admin.StackedInline):
    """
    Este Inline se usa dentro de FormAdmin.
    Actualizado con los nuevos campos.
    """
    model = Question
    extra = 0
    fields = (
        ("question_text", "type_question", "category"),
        ("is_required", "is_active", "order"),
        # Agrupamos campos de configuración en una sola línea para ahorrar espacio
        ("min_length", "max_length", "regex_validation"),
        ("min_value", "max_value", "is_integer", "is_decimal"),
    )
    show_change_link = True # Permite ir al detalle de la pregunta desde el Form

@admin.register(Question)
class QuestionAdmin(admin.ModelAdmin):
    list_display = (
        "question_text",
        "form",
        "category",
        "type_question",
        "calculation_code",    # <--- NUEVO: Para ver qué fórmula usa a simple vista
        "patient_field_mapping",
        "is_required",
        "order",
        "is_active",
    )
    list_filter = (
        "form",
        "category",
        "type_question",
        "calculation_code",    # <--- NUEVO: Filtrar por algoritmo
        "patient_field_mapping",
        "is_active",
    )
    search_fields = ("question_text", "form__name")
    list_editable = ("order", "is_active") 
    ordering = ("form", "order")
    
    # Configuramos los Fieldsets
    fieldsets = (
        (None, {
            "fields": (
                "form",
                "question_text",
                ("category", "type_question"),
                "is_required",
            )
        }),
        # --- NUEVA SECCIÓN: Lógica de Cálculo ---
        (_("Configuración de Cálculos Automáticos"), {
            "classes": ("collapse",), # Oculto por defecto para no ensuciar preguntas normales
            "description": (
                "Selecciona el algoritmo solo si el 'Tipo de pregunta' es 'Calculado'. "
                "El sistema ejecutará esta fórmula al guardar el formulario."
            ),
            "fields": (
                "calculation_code",
            )
        }),
        # ----------------------------------------
        (_("Integración con Paciente"), {
            "description": "Vincula esta pregunta a un campo del perfil (ej: 'age_month' para guardar la edad calculada).",
            "fields": (
                "patient_field_mapping",
            ),
        }),
        (_("Lógica y Dependencias"), {
            "classes": ("collapse",),
            "description": "Configura si esta pregunta depende de la respuesta de otra.",
            "fields": (
                ("depends_on_question", "visible_if_option"),
            )
        }),
        (_("Configuración de Texto"), {
            "classes": ("collapse",),
            "fields": (
                ("min_length", "max_length"),
                "regex_validation",
                "regex_error_message",
                "is_short_text",
            )
        }),
        (_("Configuración Numérica"), {
            "classes": ("collapse",),
            "fields": (
                ("min_value", "max_value"),
                ("is_integer", "is_decimal"),
            )
        }),
        (_("Metadatos"), {
            "classes": ("collapse",),
            "fields": ("is_active", "order"),
        }),
    )

    inlines = [QuestionOptionInline]

    def save_formset(self, request, form, formset, change):
        """
        Guarda los inlines (Opciones) y luego valida la consistencia.
        """
        # 1. Guardar primero (para que las opciones existan en BD)
        super().save_formset(request, form, formset, change)

        # 2. Validar consistencia usando el servicio (Clean Code)
        if isinstance(form.instance, Question):
            try:
                validate_question_options_consistency(form.instance)
            except ValidationError as e:
                # Esto mostrará el error en la parte superior del Admin
                self.message_user(request, f"Advertencia de configuración: {e.message}", level="ERROR")

    actions = ["renormalize_order",'repair_options_content']

    # 2. Definimos la acción
    @admin.action(description="🔧 Corregir secuencia (1, 3, 5 -> 1, 2, 3)")
    def renormalize_order(self, request, queryset):
        """
        Esta acción toma las preguntas seleccionadas, identifica a qué formularios pertenecen,
        y re-numera TODAS las preguntas de esos formularios secuencialmente (1, 2, 3...)
        respetando el orden relativo que tienen actualmente.
        """
        # Obtenemos los IDs únicos de los formularios afectados por la selección
        form_ids = queryset.values_list('form_id', flat=True).distinct()
        
        updated_count = 0
        
        for form_id in form_ids:
            if not form_id:
                continue
            
            # Traemos TODAS las preguntas de ese formulario, ordenadas por su 'order' actual
            # (El orden actual es "incorrecto" numéricamente, pero correcto posicionalmente)
            questions = Question.objects.filter(form_id=form_id).order_by('order', 'created')
            
            with transaction.atomic():
                # enumerate(..., start=1) nos da la secuencia perfecta: 1, 2, 3...
                for new_order, question in enumerate(questions, start=1):
                    
                    # Solo actualizamos si el número está mal
                    if question.order != new_order:
                        # ¡TRUCO CLAVE!: Usamos .update() directo en el QuerySet.
                        # ¿Por qué? Porque .update() NO llama al método save() del modelo.
                        # Así evitamos que nuestra lógica de "empujar colisiones" se dispare
                        # y se vuelva loca intentando arreglar lo que estamos arreglando.
                        Question.objects.filter(pk=question.pk).update(order=new_order)
                        updated_count += 1
        
        self.message_user(request, f"Secuencia corregida exitosamente. Se actualizaron {updated_count} preguntas.")

    @admin.action(description="🔧 Reparar Opciones (Auto-completar vacíos)")
    def repair_options_content(self, request, queryset):
        """
        Recorre las opciones de las preguntas seleccionadas.
        Si una opción tiene texto pero no valor (o viceversa), lo rellena automáticamente.
        """
        # Obtenemos todas las opciones asociadas a las preguntas seleccionadas
        # Usamos select_related para optimizar si fuera necesario, aunque aquí iteramos.
        options = QuestionOption.objects.filter(question__in=queryset)
        
        updated_count = 0
        
        with transaction.atomic():
            for option in options:
                # Guardamos el estado original para comparar
                old_text = option.option_text
                old_value = option.value

                # Aplicamos la lógica maestra de normalización (la que hicimos en el servicio)
                normalize_option_data(option)

                # Verificamos si hubo algún cambio real
                # (Comparamos str() para evitar falsos positivos con None vs "")
                has_changed = (
                    str(old_text or "").strip() != str(option.option_text or "").strip() or
                    str(old_value or "").strip() != str(option.value or "").strip()
                )

                if has_changed:
                    option.save()
                    updated_count += 1

        self.message_user(
            request, 
            f"Proceso finalizado. Se repararon/normalizaron {updated_count} opciones."
        )


@admin.register(Answer)
class AnswerAdmin(admin.ModelAdmin):
    list_display = (
        "question",
        "form_response",
        "value",
        "is_active",
        "order",  # Añadidos is_active y order
        "created",
        "modified",
    )
    list_filter = (
        "question__form",
        "question__type_question",
        "form_response__user",
        "is_active",  # Añadido is_active
        "created",
    )
    search_fields = (
        "question__question_text",
        "value",
        "form_response__user__email",
        "form_response__form__name",
    )
    date_hierarchy = "created"
    ordering = (
        "form_response",
        "order",
    )  # Ordena por el FormResponse y luego por el campo 'order'.

    # Hacemos todos los campos de solo lectura, ya que las respuestas individuales
    # generalmente se gestionan a través del `FormResponse` o la interfaz de la app.
    readonly_fields = ("form_response", "question", "value", "is_active", "order")

    # Restringe los permisos de adición, cambio y borrado directo en el admin.
    def has_add_permission(self, request):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        # Allow deletion if the user is a superuser or has admin privileges
        # (matching the logic in FormResponseAdmin for consistency)
        if request.user.is_superuser or (
            hasattr(request.user, "is_admin") and request.user.is_admin
        ):
            return True
        return False  # Deny for other users

    # Lógica para filtrar el queryset basado en los permisos de los usuarios que acceden al admin.
    def get_queryset(self, request):
        qs = super().get_queryset(request)
        if request.user.is_superuser or (
            hasattr(request.user, "is_admin") and request.user.is_admin
        ):
            return qs  # Administradores y superusuarios ven todas las respuestas.
        if hasattr(request.user, "is_nurse") and request.user.is_nurse:
            return qs.filter(form_response__user__user_type=User.UserType.PATIENT)
        if hasattr(request.user, "is_patient") and request.user.is_patient:
            return qs.filter(
                form_response__user=request.user,
            )  # Los pacientes solo ven sus propias respuestas.
        return qs.none()  # Otros roles no deberían ver respuestas.


class AnswerInline(admin.TabularInline):
    model = Answer
    extra = 0
    fields = ("question", "value", "is_active", "order")
    readonly_fields = ("question", "value", "is_active", "order")

    def has_add_permission(self, request, obj=None):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        # Allow deletion if the user is a superuser or has admin privileges
        # (matching the logic in FormResponseAdmin for consistency)
        if request.user.is_superuser or (
            hasattr(request.user, "is_admin") and request.user.is_admin
        ):
            return True
        return False  # Deny for other users


@admin.register(FormResponse)
class FormResponseAdmin(admin.ModelAdmin):
    list_display = (
        "user",
        "form",
        "status",
        "is_active",
        "order",  # Añadidos is_active y order
        "created",
        "modified",
    )
    list_filter = (
        "form",
        "status",
        "is_active",  # Añadido is_active
        "created",
        "modified",
    )
    # Búsqueda por paciente (DNI, nombres, identificador) o por enfermera.
    # (Antes incluía "user__name", campo inexistente: buscar daba error 500.)
    search_fields = (
        "identifier",
        "patient__username",
        "patient__first_name",
        "patient__last_name",
        "user__email",
        "user__first_name",
        "user__last_name",
        "form__name",
    )
    date_hierarchy = "created"  # Permite navegar por fecha de creación.
    ordering = (
        "-created",
        "order",
    )  # Ordena por fecha de creación descendente y luego por orden.

    inlines = [
        AnswerInline,
    ]  # Muestra las respuestas asociadas a este envío de formulario.

    # Estos campos no deberían ser editables después de la creación si el FormResponse
    # se gestiona principalmente a través de la interfaz de usuario.
    readonly_fields = ("user", "form", "status")

    # Definimos los fieldsets para los formularios de edición en el admin
    fieldsets = (
        (None, {"fields": ("user", "form", "status")}),
        (
            _("Base Model Settings"),
            {  # Sección para los campos de BaseModel
                "fields": ("is_active", "order"),
            },
        ),
    )
    actions = ["export_selected_to_excel", "fix_float_identifiers"]

    # Restringe los permisos de adición, cambio y borrado directo en el admin
    # si la intención es que los FormResponse se creen solo a través del proceso de llenado del formulario.
    def has_add_permission(self, request):
        return False  # Los FormResponse suelen crearse por la app, no manualmente en el admin.

    def has_change_permission(self, request, obj=None):
        # Permite la edición si es superuser o tiene un rol administrativo que pueda necesitar ajustar respuestas.
        if request.user.is_superuser or (
            hasattr(request.user, "is_admin") and request.user.is_admin
        ):
            return True
        return False  # Por defecto, no permitir cambios directos por otros roles.

    def has_delete_permission(self, request, obj=None):
        # Solo superusuarios o administradores pueden borrar FormResponse.
        if request.user.is_superuser or (
            hasattr(request.user, "is_admin") and request.user.is_admin
        ):
            return True
        return False

    # Lógica para filtrar el queryset basado en los permisos de los usuarios que acceden al admin.
    def get_queryset(self, request):
        qs = super().get_queryset(request)
        if request.user.is_superuser or (
            hasattr(request.user, "is_admin") and request.user.is_admin
        ):
            return qs  # Administradores y superusuarios ven todas las respuestas.
        if hasattr(request.user, "is_nurse") and request.user.is_nurse:
            # Las enfermeras ven respuestas de pacientes (asumiendo que FormResponse.user es un paciente).
            # Necesitarías una relación inversa o un campo en User si quieres limitar a pacientes específicos de la enfermera.
            # Por ahora, muestra todas las respuestas de usuarios tipo PACIENTE.
            return qs.filter(user__user_type=User.UserType.PATIENT)
        if hasattr(request.user, "is_patient") and request.user.is_patient:
            return qs.filter(
                user=request.user,
            )  # Los pacientes solo ven sus propias respuestas.
        return (
            qs.none()
        )  # Otros roles (como GUEST) no deberían ver respuestas en el admin.

    @admin.action(description="🔧 Corregir DNI/CE guardados como decimal (ej: 70099798.0 → 70099798) [aplica a TODOS]")
    def fix_float_identifiers(self, request, queryset):
        """
        Ignora la selección y escanea TODOS los Answer y User del sistema
        buscando valores numéricos guardados como float sin decimales reales
        (ej: "70099798.0") y los corrige.

        Casos:
        - Si el username limpio NO existe: renombra el usuario directamente.
        - Si el username limpio YA existe: reasigna todos los FormResponse del
          usuario duplicado (float) al usuario correcto, luego elimina el duplicado.
        """
        float_int_pattern = r'^\d+\.0+$'

        answers_fixed = 0
        users_renamed = 0
        users_merged = 0

        with transaction.atomic():
            # 1. Corregir Answer.value en toda la base de datos
            affected_answers = Answer.objects.filter(value__regex=float_int_pattern)
            for answer in affected_answers:
                answer.value = str(int(float(answer.value)))
                answers_fixed += 1
            if affected_answers:
                Answer.objects.bulk_update(affected_answers, ['value'])

            # 2. Corregir User.username de todos los pacientes afectados
            affected_patients = list(User.objects.filter(username__regex=float_int_pattern))
            for float_user in affected_patients:
                clean_username = str(int(float(float_user.username)))
                existing_user = User.objects.filter(username=clean_username).first()

                if existing_user:
                    # El paciente correcto ya existe: reasignar sus FormResponse
                    # (tanto como paciente como como enfermera registradora)
                    FormResponse.objects.filter(patient=float_user).update(patient=existing_user)
                    FormResponse.objects.filter(user=float_user).update(user=existing_user)
                    # El usuario float era un duplicado del bug, se elimina
                    float_user.delete()
                    users_merged += 1
                else:
                    # No hay duplicado: solo renombrar
                    float_user.username = clean_username
                    float_user.save(update_fields=['username'])
                    users_renamed += 1

        partes = []
        if answers_fixed:
            partes.append(f"{answers_fixed} respuesta(s) corregidas")
        if users_renamed:
            partes.append(f"{users_renamed} paciente(s) renombrados")
        if users_merged:
            partes.append(f"{users_merged} paciente(s) duplicados fusionados")
        if not partes:
            partes.append("nada que corregir")

        self.message_user(request, f"Corrección completada: {', '.join(partes)}.")

    def export_selected_to_excel(self, request, queryset):
        """
        Exporta uno o varios FormResponse seleccionados en el admin a un archivo Excel.
        """
        wb = openpyxl.Workbook()
        ws = wb.active
        ws.title = "Form Responses"

        # Encabezados
        first = queryset.first()
        if not first:
            self.message_user(request, "No hay datos para exportar.", level="error")
            return

        # Obtener preguntas ordenadas
        questions = list(
            Question.objects.filter(form=first.form).order_by("question_text").distinct()
        )
        question_texts = [q.question_text for q in questions]
        question_ids = [q.id for q in questions]

        headers = ["ID Respuesta", "Formulario", "Usuario", "Identificador"] + question_texts
        ws.append(headers)
        for cell in ws[1]:
            cell.font = Font(bold=True)
            cell.alignment = Alignment(wrap_text=True, vertical="top")

        # Agregar datos
        for form_response in queryset.select_related("form", "user").prefetch_related("answers__question"):
            answers = form_response.answers.all()
            answer_map = {a.question_id: a.value for a in answers}

            # Calcula edad en meses si falta
            if 11 not in answer_map and 10 in answer_map:
                birthdate = date.fromisoformat(answer_map.get(10))
                today = date.today()
                answer_map[11] = (today.year - birthdate.year) * 12 + (today.month - birthdate.month)

            dni_question_id = next((q.id for q in questions if q.question_text == "DNI"), None)
            dni_value = answer_map.get(dni_question_id, "") if dni_question_id else ""
            identifier = f"{form_response.id}_{form_response.user.email if form_response.user else 'N/A'}_{dni_value}"

            row = [
                str(form_response.id),
                form_response.form.name if form_response.form else "",
                form_response.user.email if form_response.user else "N/A",
                identifier,
            ] + [answer_map.get(q_id, "") for q_id in question_ids]
            ws.append(row)

        # Ajustar anchos
        for col in ws.columns:
            max_length = max((len(str(cell.value)) for cell in col if cell.value), default=0)
            col_letter = get_column_letter(col[0].column)
            ws.column_dimensions[col_letter].width = min(max_length + 2, 75)

        # Respuesta HTTP
        response = HttpResponse(
            content_type="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
        )
        response["Content-Disposition"] = 'attachment; filename="form_responses.xlsx"'
        wb.save(response)
        return response

    export_selected_to_excel.short_description = "Exportar seleccionados a Excel"


@admin.register(FormImportTask)
class FormImportTaskAdmin(admin.ModelAdmin):
    list_display = (
        'id', 
        'form', 
        'uploader', 
        'status', 
        'total_rows', 
        'successful_rows', 
        'failed_rows', 
        'created'
    )
    list_filter = ('status', 'form', 'created')
    search_fields = ('uploader__email', 'uploader__username', 'form__name')
    
    # Hacemos que los campos calculados y archivos sean de solo lectura 
    # para no corromper la trazabilidad
    readonly_fields = (
        'total_rows', 
        'successful_rows', 
        'failed_rows', 
        'created', 
        'modified', 
        'error_message'
    )
    
    fieldsets = (
        ('Información Principal', {
            'fields': ('form', 'uploader', 'status', 'created', 'modified')
        }),
        ('Archivos', {
            'fields': ('original_file', 'error_file')
        }),
        ('Métricas y Errores', {
            'fields': ('total_rows', 'successful_rows', 'failed_rows', 'error_message')
        }),
    )