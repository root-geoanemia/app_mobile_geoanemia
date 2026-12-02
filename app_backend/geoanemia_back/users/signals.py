# geoanemia_back/users/signals.py

from django.db.models.signals import pre_save
from django.dispatch import receiver
from django.contrib.auth import get_user_model
User = get_user_model()

@receiver(pre_save, sender=User)
def ensure_patient_identifier_on_save(sender, instance, **kwargs):
    # 1. Filtro de tipo
    if instance.user_type != User.UserType.PATIENT: 
        return

    # 2. Si faltan datos clave, no hacemos nada
    if not instance.username or not instance.birthdate:
        return

    # 3. LLAMAR AL MÉTODO DEL MODELO
    # Esto asegura que la lógica sea idéntica siempre.
    instance.generate_patient_identifier()