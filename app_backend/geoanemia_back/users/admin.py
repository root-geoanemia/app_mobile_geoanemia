from allauth.account.decorators import secure_admin_login
from django.conf import settings
from django.contrib import admin
from django.contrib.auth import admin as auth_admin
from django.contrib.auth.admin import UserAdmin as BaseUserAdmin
from django.utils.translation import gettext_lazy as _

from .models import User
from geoanemia_back.users.forms import UserChangeForm,UserCreationForm

if settings.DJANGO_ADMIN_FORCE_ALLAUTH:
    # Force the `admin` sign in process to go through the `django-allauth` workflow:
    # https://docs.allauth.org/en/latest/common/admin.html#admin
    admin.autodiscover()
    admin.site.login = secure_admin_login(admin.site.login)  # type: ignore[method-assign]


@admin.register(User)
class UserAdmin(auth_admin.UserAdmin):
    # --- CONEXIÓN DE FORMULARIOS ---
    form = UserChangeForm
    add_form = UserCreationForm
    model = User
    
    # --- 1. QUÉ COLUMNAS VER (LIST DISPLAY) ---
    list_display = [
        "id",                  # Agregamos ID para tener referencia técnica
        "email", 
        "username",            # DNI
        "get_full_name",       # Nombre completo
        "patient_identifier",  # ID Paciente (si aplica)
        "user_type",           # Rol
        "is_staff",            # Staff (permiso admin)
        "created",             # Creado
        "modified"             # Modificado
    ]

    # --- 2. QUÉ COLUMNAS SON CLICKEABLES (LINKS) ---
    # Al poner los tres, aseguras que siempre haya donde hacer click 
    # incluso si el email está vacío.
    list_display_links = ("id", "email", "username")

    # --- 3. FILTROS Y BÚSQUEDA ---
    list_filter = ["user_type", "is_staff", "is_active", "created"]
    search_fields = ["email", "username", "first_name", "last_name", "patient_identifier"]
    ordering = ["-created"] # Los más recientes primero

    # --- 4. CAMPOS DE SOLO LECTURA ---
    readonly_fields = [
        "patient_identifier", 
        "uuid", 
        "created", 
        "modified", 
        "last_login", 
        "date_joined"
    ]

    # --- 5. EDICIÓN (Formulario de usuario existente) ---
    fieldsets = (
        (None, {"fields": ("email", "password")}),
        (_("Información Personal"), {
            "fields": (
                "document_type", 
                "username", 
                "first_name", 
                "last_name", 
                "birthdate"
            )
        }),
        (_("Configuración de Rol"), {
            "fields": (
                "user_type", 
                "patient_identifier", 
                "license_number_text"
            )
        }),
        (_("Permisos"), {
            "fields": (
                "is_active", 
                "is_staff", 
                "is_superuser", 
                "groups", 
                "user_permissions"
            ),
            "classes": ("collapse",),
        }),
        (_("Auditoría"), {
            "fields": ("last_login", "date_joined", "created", "modified"),
            "classes": ("collapse",),
        }),
    )

    # --- 6. CREACIÓN (Formulario al dar click en Agregar) ---
    add_fieldsets = (
        (None, {
            "classes": ("wide",),
            "fields": (
                "user_type",
                "email",
                "username",
                "first_name",
                "last_name",
                "license_number_text",
                "password1",
                "password2", 
            ),
        }),
    )

    # Helper para el nombre completo
    @admin.display(description="Nombre Completo")
    def get_full_name(self, obj):
        return obj.get_full_name()