def normalize_option_data(option):
    """
    Aplica reglas de auto-completado y limpieza de datos antes de guardar.
    
    Reglas:
    1. Trim de espacios en blanco.
    2. Si 'option_text' falta pero hay 'value', copia 'value' a 'option_text'.
    3. Si 'value' falta pero hay 'option_text', copia 'option_text' a 'value'.
    """
    # 1. Limpieza básica (evitar None y espacios extra)
    txt = str(option.option_text or "").strip()
    val = str(option.value or "").strip()

    # 2. Lógica de Auto-completado (Mirroring)
    if txt and not val:
        # Si tengo Texto, lo uso como Valor
        val = txt
    elif val and not txt:
        # Si tengo Valor, lo uso como Texto
        txt = val

    # 3. Asignación final al objeto (Solo si cambiaron)
    # Convertimos strings vacíos a None si prefieres guardar NULL en la BD, 
    # o los dejamos como string vacío según tu diseño. Asumiremos string limpio.
    
    # (Opcional: Si quieres guardar NULL en vez de "", usa: val if val else None)
    option.option_text = txt if txt else None 
    option.value = val if val else None