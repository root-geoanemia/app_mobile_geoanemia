from datetime import date

def calculate_months_diff(start_date, end_date):
    """
    Calcula la diferencia en meses entre dos fechas.
    Útil para edad actual (end_date=hoy) o edad histórica (end_date=fecha_formulario).
    """
    if not start_date or not end_date:
        return None

    # Asegurar que sean objetos date
    d1 = start_date if isinstance(start_date, date) else start_date.date()
    # Si end_date es datetime (ej: response.created), pasarlo a date
    d2 = end_date.date() if hasattr(end_date, "date") else end_date

    # Fórmula: (Diferencia Años * 12) + Diferencia Meses
    months = (d2.year - d1.year) * 12 + (d2.month - d1.month)
    
    # Opcional: Si el día de fin es menor al día de inicio, no ha cumplido el mes completo
    # if d2.day < d1.day: months -= 1
    
    return max(0, months) # Evitar negativos