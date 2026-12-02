from django.db import transaction
from django.db.models import F, Max

def assign_next_available_order(question_instance):
    """Asigna el siguiente número al final de la lista (Para nuevas creaciones sin orden)."""
    if not question_instance.form:
        return
    QuestionModel = question_instance.__class__
    last_order = QuestionModel.objects.filter(form=question_instance.form).aggregate(Max('order'))['order__max']
    question_instance.order = 1 if last_order is None else last_order + 1

def insert_at_position(question_instance):
    """
    Empuja todo hacia abajo para hacer espacio (Para NUEVAS preguntas con orden específico).
    """
    if not question_instance.form or not question_instance.order:
        return
    QuestionModel = question_instance.__class__
    
    # Empujamos todo desde la posición deseada hacia abajo
    with transaction.atomic():
        QuestionModel.objects.filter(
            form=question_instance.form,
            order__gte=question_instance.order
        ).exclude(pk=question_instance.pk).update(order=F('order') + 1)

def reorder_sequence(question_instance, old_order):
    """
    Maneja el movimiento de una pregunta YA EXISTENTE.
    Calcula si sube o baja y desplaza solo el rango afectado.
    """
    new_order = question_instance.order
    if old_order == new_order:
        return # No hubo cambio real

    QuestionModel = question_instance.__class__
    
    with transaction.atomic():
        if new_order < old_order:
            # CASO: MOVER HACIA ARRIBA (Ej: de 5 a 2)
            # Empujamos hacia ABAJO (+1) a los que están en el camino (2, 3, 4)
            # Rango afectado: >= Nuevo Y < Viejo
            QuestionModel.objects.filter(
                form=question_instance.form,
                order__gte=new_order,
                order__lt=old_order
            ).exclude(pk=question_instance.pk).update(order=F('order') + 1)

        elif new_order > old_order:
            # CASO: MOVER HACIA ABAJO (Ej: de 2 a 5)
            # Jalamos hacia ARRIBA (-1) a los que están en el camino (3, 4, 5)
            # Rango afectado: > Viejo Y <= Nuevo
            QuestionModel.objects.filter(
                form=question_instance.form,
                order__gt=old_order,
                order__lte=new_order
            ).exclude(pk=question_instance.pk).update(order=F('order') - 1)