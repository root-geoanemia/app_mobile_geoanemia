# GeoAnemia

Sistema de tamizaje y seguimiento de anemia: las enfermeras registran pacientes y sus
controles desde la app móvil; el backend centraliza los datos, permisos, importaciones
masivas y reportes.

## Estructura del repositorio

| Carpeta | Contenido | Documentación |
|---------|-----------|---------------|
| [`app_movil/`](app_movil/) | App móvil en **Flutter** (Android / iOS) | [`app_movil/README.md`](app_movil/README.md) |
| [`app_backend/`](app_backend/) | API en **Django + Django REST Framework** (PostgreSQL, Redis, Celery, WebSockets), despliegue con Docker | [`app_backend/docs/MANUAL_BACKEND.md`](app_backend/docs/MANUAL_BACKEND.md) |
| `.github/workflows/` | CI/CD del backend: `backend-tests.yml` (tests) y `backend-deploy.yml` (despliegue al EC2). Solo se ejecutan con cambios en `app_backend/` | — |

## Documentación

- **[GeoAnemia_Documentacion_Backend.docx](GeoAnemia_Documentacion_Backend.docx)**: documentación técnica del backend (arquitectura, modelo de datos, API, roles, panel de administración y usuario por defecto, despliegue, operación y seguridad).
- [`app_backend/docs/MANUAL_BACKEND.md`](app_backend/docs/MANUAL_BACKEND.md): manual operativo detallado.

## Inicio rápido

**App móvil**
```bash
cd app_movil
flutter pub get
flutter run
```

**Backend (despliegue en el servidor)**
```bash
cd app_backend
./deploy.sh --ip                                  # por IP pública
./deploy.sh --domain api.ejemplo.com --email ops@ejemplo.com   # con dominio y HTTPS
```

Detalles de configuración, variables de entorno, roles, backups y migración en el
[manual del backend](app_backend/docs/MANUAL_BACKEND.md).
