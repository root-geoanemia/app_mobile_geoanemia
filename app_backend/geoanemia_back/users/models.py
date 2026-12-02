from typing import ClassVar

from django.contrib.auth.models import AbstractUser
from django.db import models
from django.urls import reverse
from django.utils.translation import gettext_lazy as _

from geoanemia_back.util.basemodel import BaseModel
from .managers import UserManager


class User(AbstractUser, BaseModel):
    """
    Modelo de Usuario unificado (Enfermeras y Pacientes).
    Hereda uuid, is_active, order y history de BaseModel.
    """

    class UserType(models.TextChoices):
        NURSE = "NURSE", _("Enfermero(a)")
        PATIENT = "PATIENT", _("Paciente")
        ADMIN = "ADMIN", _("Administrador")
        GUEST = "GUEST", _("Visitante")

    class DocumentType(models.TextChoices):
        DNI = "DNI", _("DNI")
        CE = "CE", _("Carné de Extranjería")
        PASSPORT = "PASSPORT", _("Pasaporte")
        OTHER = "OTHER", _("Otro")

    # --- 1. AUTENTICACIÓN Y DOCUMENTO ---
    # Login con Email
    email = models.EmailField(
        _("Correo electrónico"),
        unique=True,# AGREGAR ESTO:
        null=True,   # Permite que la base de datos guarde NULL (vital para historial y pacientes sin email)
        blank=True,  # Permite que el formulario se envíe vacío
        error_messages={
            "unique": _("Ya existe un usuario con este correo electrónico."),
        },
    )

    # Usamos 'username' para guardar el DNI/Documento.
    # Es obligatorio y único, pero NO se usa para el login principal (según tu config).
    username = models.CharField(
        _("Nro Documento / DNI"),
        max_length=150,
        unique=True,
        # --- AGREGAR ESTAS DOS LÍNEAS ---
        null=True,   # Permite nulos en la BD (Vital para la migración)
        blank=True,  # Permite vacíos en formularios
        # -------------------------------
        help_text=_("DNI o identificador único del documento."),
        error_messages={
            "unique": _("Ya existe un usuario con este número de documento."),
        },
    )

    document_type = models.CharField(
        _("Tipo de Documento"),
        max_length=20,
        choices=DocumentType.choices,
        default=DocumentType.DNI,
    )

    # --- 2. NOMBRES (Semántica compuesta) ---
    # first_name: Almacena todos los nombres (Ej: "Juan Carlos")
    first_name = models.CharField(
        _("Nombres"),
        max_length=150,
        blank=True,
        default="",
    )
    # last_name: Almacena todos los apellidos (Ej: "Pérez López")
    last_name = models.CharField(
        _("Apellidos"),
        max_length=150,
        blank=True,
        default="",
    )

    # Eliminamos el campo 'name' redundante, usaremos get_full_name()

    # --- 3. IDENTIFICADOR DE PACIENTE (Calculado) ---
    patient_identifier = models.CharField(
        _("Identificador Generado"),
        max_length=255,
        unique=True,
        null=True, blank=True,
        editable=False,
        db_index=True,
        help_text=_("Código único generado: Apellidos + Nombres + DNI + Fecha Nacimiento")
    )

    # --- 4. DATOS ESPECÍFICOS ---
    birthdate = models.DateField(
        _("Fecha de nacimiento"),
        null=True,
        blank=True,
    )

    user_type = models.CharField(
        _("Tipo de usuario"),
        max_length=50,
        choices=UserType.choices,
        default=UserType.PATIENT,
    )

    license_number_text = models.CharField(
        _("Número de Licencia (Enfermería)"),
        max_length=50,
        blank=True,
        default="",
    )

    # --- CONFIGURACIÓN DE DJANGO AUTH ---
    USERNAME_FIELD = "email"  # Login con Email
    # Campos requeridos al crear superuser (email ya es requerido por USERNAME_FIELD)
    REQUIRED_FIELDS = ["username", "first_name", "last_name"] 

    objects: ClassVar[UserManager] = UserManager()

    class Meta:
        verbose_name = _("Usuario")
        verbose_name_plural = _("Usuarios")
        ordering = ["-created"] # Ordena por fecha de creación (de TimeStampedModel)

    def __str__(self) -> str:
        # Muestra: "Pérez López, Juan Carlos (70099798)"
        return f"{self.get_full_name()} ({self.username})"

    def get_absolute_url(self) -> str:
        return reverse("users:detail", kwargs={"pk": self.pk})

    def get_full_name(self):
        """Retorna 'Apellidos, Nombres'."""
        parts = [self.last_name, self.first_name]
        full = ", ".join(filter(None, parts))
        return full if full else self.email

    def get_short_name(self):
        return self.first_name

    # --- PROPIEDADES HELPER ---
    @property
    def is_nurse(self) -> bool:
        return self.user_type == self.UserType.NURSE

    @property
    def is_patient(self) -> bool:
        return self.user_type == self.UserType.PATIENT
    
    @property
    def is_admin(self) -> bool:
        # Consideramos admin tanto al UserType.ADMIN como a los superusuarios nativos de Django
        return self.user_type == self.UserType.ADMIN

    # --- LÓGICA DE AUTO-GENERACIÓN ---
    def save(self, *args, **kwargs):
        """
        Sobrescribe save para generar automáticamente el patient_identifier
        si tenemos los datos mínimos (DNI, Nombre, Fecha).
        """
        # Solo intentamos generar si falta el identificador y tenemos los datos clave
        if not self.patient_identifier and self.username and self.birthdate:
            self.generate_patient_identifier()
        
        super().save(*args, **kwargs)

    def generate_patient_identifier(self):
        """
        Genera el hash único: INICIALES-DNI-FECHA
        Ejemplo: JPL-70099798-19951010
        """

        def get_initials(value: str) -> str:
            return "".join(
                word[0].upper()
                for word in value.strip().split()
                if word
            )

        initials = (
            get_initials(self.first_name or "") +
            get_initials(self.last_name or "")
        )

        clean_dni = str(self.username).strip()
        
        # Aquí es donde falla el código original si es string
        # clean_date = self.birthdate.strftime("%Y%m%d") 

        # --- CORRECCIÓN TEMPORAL PARA QUE NO EXPLOTE MIENTRAS DEPURAS ---
        if isinstance(self.birthdate, str):
            # Si es string (ej: "1990-10-10"), le quitamos los guiones
            clean_date = self.birthdate.replace("-", "").replace("/", "")
        elif self.birthdate:
            # Si es objeto Date, usamos strftime
            clean_date = self.birthdate.strftime("%Y%m%d")
        else:
            clean_date = "00000000"

        self.patient_identifier = f"{initials}-{clean_dni}-{clean_date}"
    
