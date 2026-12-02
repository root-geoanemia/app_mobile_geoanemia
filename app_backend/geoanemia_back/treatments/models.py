from django.db import models
from django.utils.translation import gettext_lazy as _

from geoanemia_back.users.models import User
from geoanemia_back.util.basemodel import BaseModel


class NurseObservation(BaseModel):
    # Relación con User (el paciente/apoderado al que se refiere la observación)
    user = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name="nurse_observations",  # Para acceder a las observaciones desde User
        verbose_name=_("User (Paciente/Apoderado)"),
    )

    # Campos de registro de tiempo
    start_time = models.DateTimeField(_("Start Time"))
    end_time = models.DateTimeField(_("End Time"))

    # Campos de observaciones de la enfermera
    # "Correo electrónico", "Nombre", "DNI", "Nombres" NO se incluyen directamente,
    # ya que se acceden a través de la relación 'user'.

    initial_anemia_level = models.DecimalField(
        _("Initial Anemia Level (g/dL)"),
        max_digits=4,
        decimal_places=2,
        blank=True,
        null=True,
    )
    next_medical_appointment_date = models.DateField(
        _("Next Medical Appointment Date"),
        blank=True,
        null=True,
    )

    # Percepción del estado emocional
    class EmotionalStateChoices(models.IntegerChoices):
        LOW = 1, _("1 (Bajo)")
        BELOW_AVERAGE = 2, _("2 (Por debajo del promedio)")
        AVERAGE = 3, _("3 (Promedio)")
        ABOVE_AVERAGE = 4, _("4 (Por encima del promedio)")
        GOOD = 5, _("5 (Bueno)")

    emotional_state_perception = models.IntegerField(
        _("Perception of Emotional State (1 Low, 5 Good)"),
        choices=EmotionalStateChoices.choices,
        blank=True,
        null=True,
    )
    presence_depressive_anxious_symptoms = models.BooleanField(
        _("Presence of Depressive and/or Anxious Symptoms"),
        default=False,
    )

    family_support = models.BooleanField(_("Family Support"), default=False)
    adequate_food_access = models.BooleanField(
        _("Access to Adequate Food"),
        default=False,
    )

    additional_observations = models.TextField(
        _("Additional Observations"),
        blank=True,
        null=True,
    )

    class Meta:
        verbose_name = _("Nurse Observation")
        verbose_name_plural = _("Nurse Observations")
        ordering = ["-start_time"]  # Mostrar las observaciones más recientes primero

    def __str__(self):
        # Una representación legible de la observación
        return (  # Start parentheses here
            f"Observación de enfermera para "
            f"{self.user.full_name or self.user.email} "
            f"el {self.start_time.strftime('%Y-%m-%d')}"
        )  # Close parentheses here
