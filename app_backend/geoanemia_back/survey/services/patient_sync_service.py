from django.core.exceptions import ValidationError
from django.contrib.auth import get_user_model
from django.db import transaction

User = get_user_model()

def sync_patient_from_answers(answers_list):
    """
    Sincroniza los datos del paciente basado en las respuestas del formulario.
    Maneja la concatenación de nombres/apellidos y la búsqueda por DNI (username).
    """
    if not answers_list:
        return None

    # 1. PREPARACIÓN DE DATOS
    # Diccionarios para acumular partes de nombres (listas para mantener orden)
    extracted_data = {
        "first_name_parts": [],
        "last_name_parts": [],
        "username": None,
        "birthdate": None,
        "email": None,
        "document_type": None
    }

    # Ordenamos las respuestas por el orden de la pregunta para concatenar correctamente.
    # (Ej: Primero Apellido Paterno, luego Materno)
    # Asumimos que answers_list son objetos Answer o similar con acceso a .question
    sorted_answers = sorted(answers_list, key=lambda a: a.question.order)

    for ans in sorted_answers:
        # Ignoramos respuestas vacías o sin mapeo
        if not ans.value or not ans.question.patient_field_mapping:
            continue
            
        mapping = ans.question.patient_field_mapping
        val = str(ans.value).strip()

        if mapping == "username":
            extracted_data["username"] = val
        elif mapping == "first_name":
            extracted_data["first_name_parts"].append(val)
        elif mapping == "last_name":
            extracted_data["last_name_parts"].append(val)
        elif mapping == "birthdate":
            extracted_data["birthdate"] = val
        elif mapping == "email":
            extracted_data["email"] = val
        elif mapping == "document_type":
             extracted_data["document_type"] = val

    # 2. VALIDACIÓN (Sin DNI no hay paciente)
    dni = extracted_data["username"]
    if not dni:
        return None

    # 3. CONSTRUCCIÓN DE CAMPOS FINALES
    final_first_name = " ".join(extracted_data["first_name_parts"]).strip()
    final_last_name = " ".join(extracted_data["last_name_parts"]).strip()

    # 4. TRANSACCIÓN DB
    with transaction.atomic():
        # A0. Seguridad: si el DNI pertenece a una enfermera/admin, NO se toca ese usuario.
        if User.objects.filter(username=dni).exclude(user_type=User.UserType.PATIENT).exists():
            raise ValidationError(
                f"El documento {dni} pertenece a un usuario del personal; no puede registrarse como paciente.",
            )

        # A. Buscar o Crear Usuario (Usando DNI como username)
        user, created = User.objects.get_or_create(
            username=dni,
            defaults={
                "user_type": User.UserType.PATIENT,
                "is_active": True,
                # Asignamos lo que tenemos inicialmente
                "first_name": final_first_name,
                "last_name": final_last_name,
                "birthdate": extracted_data["birthdate"],
                "email": extracted_data["email"]
            }
        )

        # B. Actualizar si ya existía (Solo si los datos son nuevos/diferentes)
        if not created:
            needs_save = False
            
            # Helper para actualizar solo si hay dato nuevo y es diferente
            def update_if_changed(field_name, new_val):
                if new_val: # Solo si el formulario trajo un valor
                    current_val = getattr(user, field_name)
                    # Comparamos strings para evitar problemas de tipos (fechas vs str)
                    if str(current_val) != str(new_val):
                        setattr(user, field_name, new_val)
                        return True
                return False

            if update_if_changed("first_name", final_first_name): needs_save = True
            if update_if_changed("last_name", final_last_name): needs_save = True
            if update_if_changed("birthdate", extracted_data["birthdate"]): needs_save = True
            # El email es la credencial de login: solo se completa si el paciente no tenía.
            if not user.email and update_if_changed("email", extracted_data["email"]): needs_save = True
            
            # Si el documento type viene en el form, también se actualiza
            if extracted_data.get("document_type"):
                 if update_if_changed("document_type", extracted_data["document_type"]): needs_save = True

            if needs_save:
                user.save() 
                # ALERTA: user.save() recalcula automáticamente el patient_identifier 
                # gracias a la lógica que pusimos en el modelo User.

    return user