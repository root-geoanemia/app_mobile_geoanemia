# Manual del backend Geoanemia

Manual de despliegue y operación del backend (Django + DRF + Channels + Celery).
Está pensado para quien recibe el proyecto: cubre desde cómo se compone el sistema
hasta cómo instalarlo en un servidor nuevo, actualizarlo, respaldarlo y resolver
problemas.

> Resumen: en el servidor, desde la carpeta del proyecto, **`./deploy.sh --ip`**
> (o `./deploy.sh --domain api.midominio.com --email yo@midominio.com`) deja todo
> instalado y funcionando. Para actualizar: **`./deploy.sh --pull`**.

## Índice

1. [Descripción y arquitectura](#1-descripción-y-arquitectura)
2. [Roles de usuario](#2-roles-de-usuario)
3. [Requisitos del servidor (EC2)](#3-requisitos-del-servidor-ec2)
4. [Despliegue en un comando](#4-despliegue-en-un-comando)
5. [Variables de entorno](#5-variables-de-entorno)
6. [Primer usuario administrador y cambio de contraseña](#6-primer-usuario-administrador-y-cambio-de-contraseña)
7. [Seed del formulario (`seed_form`)](#7-seed-del-formulario-seed_form)
8. [Migración desde el stack antiguo](#8-migración-desde-el-stack-antiguo)
9. [Backups y restauración](#9-backups-y-restauración)
10. [Actualizar la versión](#10-actualizar-la-versión)
11. [Logs y troubleshooting](#11-logs-y-troubleshooting)
12. [Desarrollo local y tests](#12-desarrollo-local-y-tests)
13. [Seguridad: qué está resuelto y qué vigilar](#13-seguridad-qué-está-resuelto-y-qué-vigilar)

---

## 1. Descripción y arquitectura

### Qué es

API REST (Django 5 + Django REST Framework) para la app móvil de Geoanemia, más el
panel de administración de Django. Incluye WebSockets (Django Channels) para
informar el progreso de importaciones masivas y tareas en segundo plano (Celery).

### Aplicaciones Django (`geoanemia_back/`)

| App | Para qué sirve |
|-----|----------------|
| `users` | Modelo `User` único (tipos `NURSE`, `PATIENT`, `ADMIN`, `GUEST`), login por **email** con JWT (`POST /api/users/login/`), registro. |
| `survey` | Núcleo del dominio: formularios (`Form`), preguntas, opciones, respuestas (`FormResponse`/`Answer`), importación y exportación masiva (Excel/CSV/JSON). |
| `information` | Contenido informativo y eventos (pueden tener archivos adjuntos). |
| `treatments` | Registros de tratamientos. |

Rutas útiles: API en `/api/…`, documentación Swagger en `/api/docs/` (requiere
sesión/credenciales), admin en `/admin/`, WebSocket de importaciones en
`/ws/imports/?token=<JWT>`.

### Servicios Docker (`docker-compose.production.yml`)

| Servicio | Imagen | Función | ¿Expuesto a Internet? |
|----------|--------|---------|-----------------------|
| `traefik` | `traefik:v3.3` | Único punto de entrada: HTTP/HTTPS, certificados Let's Encrypt, enruta a `django` y `media` | **Sí** (80, puerto legacy, 443 en modo dominio) |
| `django` | imagen propia | `gunicorn` + workers `uvicorn` (ASGI: HTTP + WebSocket), puerto interno 5000 | No |
| `celeryworker` | misma imagen | Tareas en segundo plano (importaciones) | No |
| `celerybeat` | misma imagen | Tareas periódicas | No |
| `postgres` | `postgres:16` | Base de datos (volumen `production_postgres_data`) | **No** |
| `redis` | `redis:7-alpine` | Broker de Celery, caché y capa de canales (WebSocket) | **No** |
| `media` | `nginx:1.27-alpine` | Sirve los archivos subidos (`/media/`) desde un volumen, solo lectura | Solo vía Traefik |
| `flower` | misma imagen | Monitor de Celery. **Desactivado por defecto**; si se activa solo escucha en `127.0.0.1` del servidor y exige usuario/clave | No |

```
                    Internet (app móvil / navegador)
                               |
              80 / 8000(legacy) / 443 (solo modo dominio)
                               v
                      +----------------+
                      |    traefik     |  TLS + Let's Encrypt (modo dominio)
                      +--------+-------+
                 /media/*      |        resto (/api, /admin, /ws, /static)
              +----------------+------------------+
              v                                   v
        +-----------+                     +-----------------+
        |   media   |                     |     django      |  gunicorn + uvicorn (ASGI)
        |  (nginx)  |                     |  HTTP + WebSock |
        +-----+-----+                     +---+---------+---+
              |                               |         |
       volumen production_media <-------------+         |
                                                        |
        +---------------+  +-------------+  +----------v--+
        | celeryworker  |  | celerybeat  |  |    redis    |
        +-------+-------+  +------+------+  +-------------+
                |                 |
                +--------+--------+
                         v
                  +-------------+
                  |  postgres   |  volumen production_postgres_data
                  +-------------+
          (postgres, redis, django, celery: solo red interna de Docker)
```

Archivos relevantes del repositorio:

| Archivo | Contenido |
|---------|-----------|
| `deploy.sh` | Despliegue en un comando (idempotente) |
| `docker-compose.production.yml` | Stack de producción (modo IP y modo dominio) |
| `docker-compose.local.yml` | Desarrollo local |
| `scripts/backup.sh`, `scripts/restore.sh` | Respaldo y restauración |
| `scripts/migrate_from_local_stack.sh` | Migración única desde el stack antiguo |
| `scripts/lib.sh` | Funciones comunes de los scripts |
| `compose/production/` | Dockerfiles y scripts de arranque de producción |
| `config/settings/production.py` | Ajustes de Django de producción (todo por variables de entorno) |
| `.envs/.production/*.example` | **Plantillas** de configuración (las únicas que se versionan) |
| `../.github/workflows/` (raíz del repo) | CI: tests (`backend-tests.yml`) y despliegue (`backend-deploy.yml`); solo se disparan con cambios en `app_backend/` |

Archivos **generados** en el servidor (nunca se suben a git): `.envs/.production/.django`,
`.postgres`, `.stack` y `.generated/traefik/*`.

### Dos modos de despliegue

| | Modo **IP** | Modo **dominio** |
|-|-------------|------------------|
| Cómo | `./deploy.sh --ip` | `./deploy.sh --domain api.x.com --email ops@x.com` |
| Acceso | `http://<IP>` y `http://<IP>:8000` | `https://api.x.com` |
| TLS | No (HTTP) | Sí, Let's Encrypt automático, HTTP → HTTPS |
| Cookies seguras / HSTS | No (para que el admin funcione por http) | Sí (HSTS 1 h por defecto, configurable) |
| Acceso por IP | Sí | Desactivado (activable con `--allow-ip-access`) |

El puerto "legacy" (por defecto **8000**) existe porque la app móvil actual llama a
`http://<IP>:8000`. Se puede cambiar con `--legacy-port`.

---

## 2. Roles de usuario

Se distinguen por el campo `user_type` del modelo `User`:

| Rol | Qué puede hacer |
|-----|-----------------|
| **ENFERMERA** (`NURSE`) | Registra pacientes y llena formularios. Por defecto ve los registros de **todas** las enfermeras; con `NURSE_SEES_ONLY_OWN=true` ve y gestiona **solo los que ella creó** (ver §5.1). Solo puede eliminar los registros que ella creó. |
| **ADMIN** (`ADMIN`) | Ve y gestiona **todo**: todos los registros, formularios, usuarios, importaciones/exportaciones. Puede borrar formularios y respuestas. Los superusuarios del panel `/admin/` también. |
| **PACIENTE** (`PATIENT`) | Persona atendida; su identificador (`patient_identifier`) se genera con iniciales + DNI + fecha de nacimiento. Es el sujeto de los registros. |
| `GUEST` | Visitante sin privilegios. |

El inicio de sesión es por **correo electrónico**; el campo `username` guarda el
DNI/documento.

---

## 3. Requisitos del servidor (EC2)

* Ubuntu 22.04/24.04 (o similar), **2 vCPU / 2 GB de RAM como mínimo** (4 GB recomendado) y ~20 GB de disco.
* **Docker Engine + plugin Compose v2** (`docker compose version`), `git`, `curl`, `openssl`.
  ```bash
  curl -fsSL https://get.docker.com | sudo sh
  sudo usermod -aG docker $USER      # cerrar sesión y volver a entrar
  ```
* **IP elástica (Elastic IP)** asociada a la instancia. Sin ella la IP pública cambia
  al reiniciar y la app móvil dejaría de conectar. Muy recomendable.
* **Security Group** (entrada):

  | Puerto | Para qué | ¿Abrir? |
  |--------|----------|---------|
  | 22 | SSH (idealmente solo desde su IP) | Sí |
  | 80 | HTTP (y reto de Let's Encrypt en modo dominio) | Sí |
  | 8000 (o el `--legacy-port`) | Acceso actual de la app móvil | Sí (modo IP, o modo dominio con `--allow-ip-access`) |
  | 443 | HTTPS | Solo modo dominio |
  | **5432** | PostgreSQL | **NO** |
  | **6379** | Redis | **NO** |
  | **5555** | Flower | **NO** (se accede por túnel SSH) |

* Clonar el repositorio, p. ej. en `~/app/app_mobile_geoanemia`. El backend está en la carpeta `app_backend/`.

---

## 4. Despliegue en un comando

### 4.1 Servidor nuevo, modo IP

```bash
git clone <URL-del-repo> ~/app/app_mobile_geoanemia
cd ~/app/app_mobile_geoanemia/app_backend
./deploy.sh --ip
```

Qué hace `deploy.sh` (todo idempotente, se puede repetir):

1. Genera `.envs/.production/.django`, `.postgres` y `.stack` desde las plantillas
   `.example`, con secretos aleatorios fuertes (`openssl rand`), permisos `600`.
2. Detecta la IP pública (metadatos de EC2 IMDSv2; si falla, un servicio externo; si
   falla, la pregunta). Se puede forzar con `--public-ip A.B.C.D`.
3. Genera la configuración de Traefik (`.generated/traefik/`).
4. Construye las imágenes, levanta Postgres/Redis y espera a que Postgres esté sano.
5. Aplica migraciones, levanta todo el stack, ejecuta `collectstatic`.
6. Crea (si no existe) el superusuario a partir de `DJANGO_SUPERUSER_*`.
7. Ejecuta `python manage.py seed_form` si el comando existe.
8. Muestra el estado y las URLs.

Al terminar la **primera vez** (en una terminal interactiva) imprime **una sola vez** la
contraseña generada del administrador con el aviso "GUARDE ESTA CONTRASEÑA". Quedó
guardada únicamente en `.envs/.production/.django` (permisos 600). Si se ejecuta sin
terminal (p. ej. desde GitHub Actions) no la imprime: léala en el servidor con
`grep DJANGO_SUPERUSER_PASSWORD .envs/.production/.django`.

URLs resultantes: `http://<IP>/` y `http://<IP>:8000/` (API en `/api/`, admin en `/admin/`).

### 4.2 Servidor nuevo, modo dominio (HTTPS)

Requisitos previos: un registro DNS **A** `api.midominio.com → IP elástica` ya propagado
y los puertos 80 y 443 abiertos.

```bash
./deploy.sh --domain api.midominio.com --email ops@midominio.com
# y, si la app móvil actual todavía usa http://IP:8000, mientras migra al dominio:
./deploy.sh --domain api.midominio.com --email ops@midominio.com --allow-ip-access
```

Traefik obtiene y renueva solo el certificado de Let's Encrypt (almacenado en el volumen
`production_traefik_acme`). HTTP se redirige a HTTPS, las cookies son seguras y se envía
HSTS. Si el DNS aún no apunta al servidor, el certificado no se emitirá hasta que lo haga
(Traefik reintenta; mire `./deploy.sh logs traefik`).

> **HSTS**: por defecto 3600 s (1 hora), para poder corregir errores. Cuando confirme que
> el HTTPS funciona, súbalo: en `.envs/.production/.django` agregue
> `DJANGO_SECURE_HSTS_SECONDS=31536000` y ejecute `./deploy.sh`.

### 4.3 Pasar de IP a dominio

1. Cree el registro DNS y espere a que resuelva (`getent hosts api.midominio.com`).
2. Abra el puerto 443 en el Security Group.
3. En el servidor: `./deploy.sh --domain api.midominio.com --email ops@midominio.com --allow-ip-access`
   (mantiene `http://IP:8000` funcionando para la app antigua).
4. Publique una versión de la app móvil que use `https://api.midominio.com` (y
   `wss://api.midominio.com/ws/imports/` para el WebSocket).
5. Cuando ya nadie use la IP: `./deploy.sh --domain api.midominio.com --email ops@midominio.com`
   (sin `--allow-ip-access`; deja de servirse por IP). Los datos no se tocan.

Para volver a modo IP: `./deploy.sh --ip`.

### 4.4 Opciones de `deploy.sh`

| Opción | Efecto |
|--------|--------|
| `--ip` / `--domain D --email E` | Elige el modo (se recuerda en `.envs/.production/.stack`) |
| `--public-ip A.B.C.D` | Fija la IP pública (si no, se autodetecta) |
| `--allow-ip-access` | En modo dominio, mantiene también `http://IP:PUERTO_LEGACY` |
| `--http-port N` | Puerto HTTP público (defecto 80; en modo dominio debe ser 80) |
| `--legacy-port N` | Puerto adicional legacy (defecto 8000) |
| `--pull` | `git pull --ff-only` antes de desplegar |
| `--flower` | Activa Flower (solo `127.0.0.1:5555` del servidor) |
| `--skip-seed` | No ejecuta `seed_form` |
| `--reset-admin-password` | Reemplaza la contraseña del admin por la de `.envs/.production/.django` |
| `--init-only` | Solo genera configuración, no levanta nada |
| `--force-old-stack` | Despliega aunque el stack antiguo siga corriendo (no recomendado) |

Subcomandos: `./deploy.sh status`, `./deploy.sh logs [servicio]`, `./deploy.sh down`
(detiene sin borrar datos) y `./deploy.sh compose <args>` (cualquier `docker compose`
con el archivo y variables correctos, p. ej. `./deploy.sh compose exec django /entrypoint bash`).

> Use siempre `deploy.sh compose …` en lugar de `docker compose …` a pelo: el archivo
> necesita las variables de `.stack`.

### 4.5 Flower (opcional)

`./deploy.sh --flower` lo activa en `127.0.0.1:5555` del servidor (usuario/clave:
`CELERY_FLOWER_USER` / `CELERY_FLOWER_PASSWORD` del `.django`). Desde su PC:
`ssh -L 5555:127.0.0.1:5555 ubuntu@<IP>` y abrir `http://localhost:5555`. Para
desactivarlo: edite `ENABLE_FLOWER=false` en `.stack` y ejecute `./deploy.sh`.

---

## 5. Variables de entorno

Las plantillas comentadas, con la misma información, son la referencia versionada:
`.envs/.production/.django.example`, `.postgres.example` y `.stack.example`.
Los archivos reales (`.django`, `.postgres`, `.stack`) se **generan** y **no** se suben a git
(`.gitignore` lo impide). Regla: una variable vacía se trata como no definida.
Tras editar un archivo, ejecute `./deploy.sh` para aplicar.

### 5.1 `.envs/.production/.django` (aplicación)

| Variable | Obligatoria | Por defecto | Descripción |
|----------|:-----------:|-------------|-------------|
| `DJANGO_SETTINGS_MODULE` | sí | `config.settings.production` | Módulo de ajustes. |
| `DJANGO_SECRET_KEY` | **sí** | generada por `deploy.sh` | Clave secreta de Django. Sin ella la app no arranca. **No cambiarla** sin necesidad: invalida sesiones y tokens. |
| `DJANGO_ADMIN_URL` | no | `admin/` | Ruta del admin (termina en `/`). |
| `DJANGO_ALLOWED_HOSTS` | no | se deduce de `.stack` (dominio, IP, localhost) | Hosts permitidos, separados por coma. |
| `DJANGO_CSRF_TRUSTED_ORIGINS` | no | se deduce de `.stack` (`https://dominio`, `http://IP[:puerto]`) | Orígenes confiables para CSRF. |
| `DJANGO_ACCOUNT_ALLOW_REGISTRATION` | no | `False` | Registro por las pantallas web de allauth (no afecta a la API de la app). |
| `DJANGO_SUPERUSER_EMAIL` | sí | `admin@geoanemia.com` | Correo del primer administrador. |
| `DJANGO_SUPERUSER_USERNAME` | no | `admin` | `username` (documento) del admin inicial. |
| `DJANGO_SUPERUSER_PASSWORD` | sí | generada por `deploy.sh` | Contraseña inicial. Solo se usa si el usuario aún no existe (o con `--reset-admin-password`). |
| `DJANGO_SECURE_HSTS_SECONDS` | no | `3600` (modo dominio) / `0` (modo IP) | Segundos de HSTS. Subir a `31536000` cuando el HTTPS esté probado. |
| `DJANGO_SECURE_HSTS_INCLUDE_SUBDOMAINS` | no | `False` | HSTS en subdominios. |
| `DJANGO_SECURE_HSTS_PRELOAD` | no | `False` | Marca de precarga HSTS (solo si se registra el dominio en la lista de precarga). |
| `DJANGO_SECURE_SSL_REDIRECT` | no | `True` en modo dominio sin `--allow-ip-access`; `False` en el resto | Redirección HTTP → HTTPS en Django (Traefik ya redirige). |
| `NURSE_SEES_ONLY_OWN` | no | `false` | `false`: cada enfermera ve los registros de todas (comportamiento histórico). `true`: cada enfermera ve solo los suyos (listados, detalle, edición, totales por distrito, exportes e historial de importaciones). El admin siempre ve todo. Requiere reiniciar (`./deploy.sh`). |
| `WEB_CONCURRENCY` | no | `2` | Workers de gunicorn. |
| `CELERY_CONCURRENCY` | no | `2` | Procesos del worker de Celery. |
| `CONN_MAX_AGE` | no | `0` | Reutilización de conexiones a Postgres (segundos). |
| `REDIS_URL` | sí | `redis://redis:6379/0` | Redis (broker Celery, caché y canales WebSocket). |
| `CELERY_FLOWER_USER` / `CELERY_FLOWER_PASSWORD` | si usa Flower | `flower` / generada | Credenciales de Flower. |
| `DJANGO_DEFAULT_FROM_EMAIL` | no | `Geoanemia-back <noreply@geoanemia.com>` | Remitente de correos. |
| `DJANGO_SERVER_EMAIL`, `DJANGO_EMAIL_SUBJECT_PREFIX` | no | remitente / `[Geoanemia-back] ` | Correo de errores y prefijo. |
| `SENDGRID_API_KEY` | no | — | Si está definida, los correos salen por SendGrid. |
| `EMAIL_HOST`, `EMAIL_PORT`, `EMAIL_HOST_USER`, `EMAIL_HOST_PASSWORD`, `EMAIL_USE_TLS` | no | puerto 587, TLS sí | Correo por SMTP (si no hay SendGrid). |
| *(sin ninguna de las anteriores)* | — | — | Los correos se **escriben en el log** (backend de consola); no se envían. |
| `USE_S3` | no | `false` | `true` guarda los archivos subidos en Amazon S3 en vez del disco local. |
| `DJANGO_AWS_ACCESS_KEY_ID`, `DJANGO_AWS_SECRET_ACCESS_KEY`, `DJANGO_AWS_STORAGE_BUCKET_NAME` | solo si `USE_S3=true` | — | Credenciales y bucket S3. |
| `DJANGO_AWS_S3_REGION_NAME`, `DJANGO_AWS_S3_CUSTOM_DOMAIN`, `DJANGO_AWS_S3_MAX_MEMORY_SIZE` | no | — / — / 100 MB | Opciones de S3 / CloudFront. |

Fijos en el ajuste de producción (no configurables): `DEBUG=False`, cookies `HttpOnly`,
`X-Frame-Options: DENY`, `nosniff`, `Referrer-Policy: same-origin`, y cookies/HSTS/redirección
activos solo cuando se sirve por HTTPS.

### 5.2 `.envs/.production/.postgres` (base de datos)

| Variable | Obligatoria | Por defecto | Descripción |
|----------|:-----------:|-------------|-------------|
| `POSTGRES_HOST` | sí | `postgres` | Nombre del servicio (no cambiar). |
| `POSTGRES_PORT` | sí | `5432` | Puerto interno. |
| `POSTGRES_DB` | sí | `geoanemia` | Nombre de la base. |
| `POSTGRES_USER` | sí | `geoanemia` | Usuario (no puede ser `postgres`: lo exigen los scripts de backup del proyecto). |
| `POSTGRES_PASSWORD` | sí | generada | Contraseña. **Solo se lee al crear el volumen**: cambiarla después en este archivo no la cambia en la base (haría falta `ALTER USER`). |

### 5.3 `.envs/.production/.stack` (cómo se despliega)

Lo escribe `deploy.sh` a partir de sus flags; también se puede editar y re-ejecutar `./deploy.sh`.

| Variable | Defecto | Descripción |
|----------|---------|-------------|
| `DEPLOY_MODE` | `ip` | `ip` o `domain`. |
| `PUBLIC_IP` | autodetectada | IP pública (modo IP, o dominio con `ALLOW_IP_ACCESS`). |
| `DOMAIN` | — | Dominio (modo dominio). |
| `ACME_EMAIL` | — | Correo para Let's Encrypt (modo dominio). |
| `HTTP_PORT` | `80` | Puerto HTTP público (en modo dominio debe ser 80). |
| `LEGACY_PORT` | `8000` | Puerto HTTP adicional (compatibilidad con la app actual). |
| `HTTPS_PORT` | `443` | Puerto HTTPS público (modo dominio). |
| `ALLOW_IP_ACCESS` | `false` | Modo dominio: mantener también el acceso HTTP por IP. |
| `ENABLE_FLOWER` | `false` | Activa el servicio Flower. |
| `FLOWER_HOST_PORT` | `5555` | Puerto de Flower en `127.0.0.1` del servidor. |
| `LEGACY_HOST_IP`, `HTTPS_HOST_IP` | calculadas | Interfaz donde se publica cada puerto (no editar). |

Variables opcionales de entorno al invocar `deploy.sh` (equivalentes a los flags):
`DOMAIN`, `ACME_EMAIL`, `PUBLIC_IP`; y `BACKUP_DIR`, `BACKUP_KEEP_DAYS` para los backups.

---

## 6. Primer usuario administrador y cambio de contraseña

* El administrador se crea **de forma idempotente** en cada despliegue con
  `DJANGO_SUPERUSER_EMAIL` / `DJANGO_SUPERUSER_PASSWORD` (nunca hay contraseña fija en el
  código). Si ya existe, no se toca su contraseña.
* Iniciar sesión: `http(s)://…/admin/` con el correo y la contraseña impresa por `deploy.sh`.
* **Cambiar la contraseña** (recomendado tras el primer ingreso), una de dos:
  * desde el admin (menú del usuario → *Cambiar contraseña*), o
  * por consola:
    ```bash
    ./deploy.sh compose exec django /entrypoint python manage.py changepassword admin@geoanemia.com
    ```
* Si edita `DJANGO_SUPERUSER_PASSWORD` en `.envs/.production/.django` y quiere que se aplique a un
  usuario ya existente: `./deploy.sh --reset-admin-password`.
* Crear otros administradores: `./deploy.sh compose exec django /entrypoint python manage.py createsuperuser`
  (pedirá email, username, nombres y contraseña). Para usuarios normales use el admin
  (`user_type` = NURSE / PATIENT / ADMIN).

---

## 7. Seed del formulario (`seed_form`)

`deploy.sh` ejecuta `python manage.py seed_form` en cada despliegue **si el comando
existe** en esa versión del código (lo detecta con `manage.py help --commands`). El comando
es idempotente: crea la estructura del formulario de encuestas si no existe y no duplica
nada si se vuelve a ejecutar. Manualmente:

```bash
./deploy.sh compose exec -T django /entrypoint python manage.py seed_form
```

Para omitirlo en un despliegue: `./deploy.sh --skip-seed`.

---

## 8. Migración desde el stack antiguo

**Situación previa** (EC2 actual): se desplegaba el stack "local" (`docker-compose.yml`:
`DEBUG=True`, `uvicorn --reload`, Postgres y Flower publicados en `0.0.0.0`) con un
Traefik aparte (`traefik_configuration/`). Los datos están en el volumen Docker
`geoanemia_back_local_postgres_data_default` (contenedor `geoanemia_back_local_postgres_default`)
y los archivos subidos en la carpeta del repositorio (`geoanemia_back/media/`).

El nuevo stack usa volúmenes distintos (`geoanemia_production_postgres_data`,
`geoanemia_production_media`), por lo que **hay que copiar los datos una vez**. El script
`scripts/migrate_from_local_stack.sh` lo hace sin perder nada y **sin borrar el volumen antiguo**.

`deploy.sh` se niega a desplegar mientras el stack antiguo siga corriendo (evita crear una
base vacía y choques de puertos), por eso el orden importa.

### Pasos (en el EC2 actual)

1. **Aviso**: habrá unos minutos de indisponibilidad. Hágalo en horario de baja actividad.
2. Clone el repositorio nuevo **en otra carpeta** (el código antiguo en `~/app/geoanemia-back`
   no se toca y queda como respaldo junto con sus `.env`):
   ```bash
   git clone <URL-del-repo> ~/app/app_mobile_geoanemia
   cd ~/app/app_mobile_geoanemia/app_backend
   ```
   El script encuentra el stack antiguo por el nombre de sus contenedores, no por la carpeta.
3. Ejecute la migración, indicando el modo (lo de la derecha de `--` se pasa a `deploy.sh`):
   ```bash
   # Modo IP (la app móvil usa http://IP, puerto 80; también se sirve en :8000):
   ./scripts/migrate_from_local_stack.sh -- --ip

   # o modo dominio manteniendo también el acceso por IP durante la transición
   # (el stack antiguo ya servía service.back.geoanemia.com con Let's Encrypt):
   ./scripts/migrate_from_local_stack.sh -- --domain service.back.geoanemia.com --email ops@geoanemia.com --allow-ip-access
   ```
4. El script:
   1. genera la configuración de producción y levanta **solo** el Postgres nuevo;
   2. detiene django/celery/flower antiguos (el Postgres antiguo sigue encendido);
   3. hace `pg_dump` del Postgres antiguo → `backups/pre_migration_<fecha>.dump`;
   4. restaura en el Postgres nuevo y **compara el conteo de filas de cada tabla**; si no
      coinciden, aborta dejando el stack antiguo intacto;
   5. copia los archivos `media` del directorio del repositorio al volumen nuevo;
   6. detiene (sin borrar volúmenes) Redis, Postgres y el Traefik antiguos;
   7. ejecuta `./deploy.sh --reset-admin-password`: migraciones, collectstatic, seed y
      **reemplaza la contraseña del admin** (la antigua era débil) por la nueva generada,
      que se imprime una vez.
5. Compruebe: `./deploy.sh status`, entre al admin, verifique que los registros están.
6. **Otros usuarios**: las contraseñas de las demás cuentas se migran tal cual (son hashes).
   Pida cambiar cualquier contraseña débil conocida.
7. **Rote los secretos que estuvieron en git** (`DJANGO_SECRET_KEY` antigua, claves AWS,
   SendGrid, contraseñas de Postgres/Flower): el repositorio los expuso. Al migrar, la
   `DJANGO_SECRET_KEY` y las contraseñas nuevas son distintas (se invalidan los tokens JWT
   emitidos: la app pedirá iniciar sesión de nuevo). Revoque en AWS/SendGrid las claves viejas.
8. Cuando esté conforme (días después), puede liberar disco: `docker rm` de los contenedores
   antiguos y, si **está seguro**, `docker volume rm geoanemia_back_local_postgres_data_default`
   (opcional; mientras exista sirve de respaldo).

### Rollback (volver al stack antiguo)

```bash
cd ~/app/app_mobile_geoanemia/app_backend
./deploy.sh down                                   # detiene el stack nuevo (no borra datos)
git checkout <commit-anterior>                     # versión con el docker-compose.yml antiguo
docker start geoanemia_back_local_postgres_default geoanemia_back_local_redis_default
docker compose -f docker-compose.yml up -d         # (y traefik_configuration/ si usaba dominio)
```

Los datos del volumen antiguo son los de antes de migrar; los cambios hechos en el stack
nuevo no se copian de vuelta (haga un `scripts/backup.sh` si necesita conservarlos).

### Opciones del script

`--skip-media` (no copiar archivos), `--no-deploy` (no ejecutar `deploy.sh` al final),
`--force` (permitir restaurar sobre una base nueva con datos o repetir una migración ya
marcada en `.envs/.production/.migrated_from_local`).

---

## 9. Backups y restauración

### Hacer un backup

```bash
./scripts/backup.sh
```

Genera en `./backups/` (carpeta ignorada por git, permisos 700):

* `geoanemia_db_<fecha>.dump` — `pg_dump` en formato custom (comprimido);
* `geoanemia_media_<fecha>.tar.gz` — archivos subidos (omitido si usa S3);
* borra los backups con más de 14 días (`BACKUP_KEEP_DAYS=30` para cambiarlo).

Otro directorio: `BACKUP_DIR=/backups ./scripts/backup.sh` (debe existir y ser escribible).

**Backup automático diario** (cron del usuario que despliega, `crontab -e`):

```cron
15 3 * * * cd /home/ubuntu/app/app_mobile_geoanemia/app_backend && ./scripts/backup.sh >> backups/backup.log 2>&1
```

**Copie los backups fuera del servidor** (S3, otro equipo): un backup que vive solo en el
mismo disco no protege de perder la máquina. Ejemplo:
`aws s3 cp backups/ s3://mi-bucket/geoanemia/ --recursive`.

Alternativa de Cookiecutter dentro del contenedor (guarda en el volumen `/backups` de
Postgres): `./deploy.sh compose exec postgres backup`, `… backups`, `… restore <archivo>`.

### Restaurar

```bash
./scripts/restore.sh backups/geoanemia_db_20261201T031500.dump
# con archivos media:
./scripts/restore.sh backups/geoanemia_db_….dump --media backups/geoanemia_media_….tar.gz
```

Pide confirmación (`--yes` para omitirla), hace antes un backup de seguridad, detiene
django/celery, restaura con `pg_restore --clean --if-exists`, aplica migraciones pendientes
y vuelve a levantar todo. **Reemplaza** los datos actuales.

Restaurar en un servidor nuevo: instale con `./deploy.sh --ip` (o dominio), copie el `.dump`
y ejecute `./scripts/restore.sh` con ese archivo.

---

## 10. Actualizar la versión

```bash
cd ~/app/app_mobile_geoanemia/app_backend
./deploy.sh --pull
```

Hace `git pull --ff-only`, reconstruye imágenes, aplica migraciones, reinicia los servicios
con cambios y vuelve a ejecutar el seed. Los datos (volúmenes) no se tocan. Haga un
`./scripts/backup.sh` antes de actualizaciones grandes.

**Despliegue automático (GitHub Actions)**: al hacer push a `master`/`main` se ejecutan los
tests (`.github/workflows/backend-tests.yml` (raíz del repo): pytest con Postgres y Redis, validación de
`docker compose` y construcción de la imagen) y, **solo si pasan**, el workflow
`deploy_dev_ec2.yml` entra por SSH al EC2 y ejecuta `./deploy.sh --pull`. Secrets del
repositorio: `EC2_HOST`, `EC2_USER`, `EC2_PRIVATE_KEY` (y, opcional, la variable
`EC2_APP_DIR` si el directorio no es `~/app/app_mobile_geoanemia/app_backend`). Requiere que el primer
despliegue (y la migración) se haya hecho a mano en una terminal.

---

## 11. Logs y troubleshooting

```bash
./deploy.sh status                  # estado de los contenedores
./deploy.sh logs                    # todos los servicios (Ctrl+C para salir)
./deploy.sh logs django             # un servicio: django, celeryworker, celerybeat, traefik, postgres, redis, media
./deploy.sh compose exec django /entrypoint python manage.py shell    # consola de Django
```

Los logs rotan solos (5 archivos de 10 MB por contenedor).

| Síntoma | Causa probable y solución |
|---------|---------------------------|
| `deploy.sh` dice "El stack ANTIGUO sigue corriendo" | Falta migrar: sección [8](#8-migración-desde-el-stack-antiguo). |
| `Bad Request (400)` al abrir la web / API | `Host` no permitido: el acceso es por una IP/dominio que no coincide con `.stack`. Si la IP pública cambió, ejecute `./deploy.sh --ip` (re-detecta) o use una Elastic IP. |
| `403 CSRF verification failed` en el admin | Falta el origen en `DJANGO_CSRF_TRUSTED_ORIGINS` (se deduce de la IP/dominio; revise `.stack`). |
| No se puede iniciar sesión en el admin por `http` | En modo dominio las cookies son seguras: use `https://dominio/admin/`. En modo IP funciona por http. |
| El certificado HTTPS no se emite | DNS no apunta al servidor, puerto 80 cerrado en el Security Group, o límites de Let's Encrypt. Vea `./deploy.sh logs traefik`. |
| `Port is already allocated` al levantar | Otro proceso usa el 80/8000/443. Cambie `--http-port`/`--legacy-port` o detenga el otro servicio. |
| WebSocket `/ws/imports/` responde 403 | Falta el `?token=<JWT>` válido en la URL, o el cliente envía un `Origin` que no está en `ALLOWED_HOSTS`. Es un `AllowedHostsOriginValidator`: el cliente debe mandar `Origin` cuyo host sea la IP/dominio del servidor. |
| Las importaciones se quedan "pendientes" | El worker de Celery no corre: `./deploy.sh logs celeryworker`. |
| Errores 500 | `./deploy.sh logs django`. Los errores se registran en el log (el correo a admins solo sale si hay SendGrid/SMTP). |
| `django` queda `unhealthy` | `./deploy.sh logs django`; suele ser una variable obligatoria ausente (`DJANGO_SECRET_KEY`) o la base sin migrar. |
| Disco lleno | `docker system df`; `docker image prune -f`; revise `backups/`. |

Reinicio completo sin perder datos: `./deploy.sh down && ./deploy.sh`.
**Nunca** use `docker compose down -v` (borra los volúmenes con la base de datos).

---

## 12. Desarrollo local y tests

### Con Docker (recomendado)

```bash
cp .envs/.local/.django.example   .envs/.local/.django
cp .envs/.local/.postgres.example .envs/.local/.postgres
docker compose -f docker-compose.local.yml up --build
```

Levanta Django con recarga automática (`uvicorn --reload`, `config.settings.local`),
Postgres, Redis, Celery y Flower. Para tener un superusuario de desarrollo, descomente
`DJANGO_SUPERUSER_EMAIL` / `DJANGO_SUPERUSER_PASSWORD` en `.envs/.local/.django` (no hay
contraseña por defecto) o use
`docker compose -f docker-compose.local.yml exec django python manage.py createsuperuser`.

### Sin Docker

Requiere Python 3.12, Postgres y Redis:

```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements/local.txt
export DATABASE_URL=postgres://usuario:clave@localhost:5432/geoanemia
export REDIS_URL=redis://localhost:6379/0
python manage.py migrate && python manage.py runserver
```

### Tests

Las pruebas **necesitan PostgreSQL** (no SQLite). Por ejemplo con un contenedor desechable:

```bash
docker run -d --name pg-test -p 5440:5432 -e POSTGRES_USER=geoanemia -e POSTGRES_PASSWORD=geoanemia -e POSTGRES_DB=geoanemia postgres:16
export DATABASE_URL=postgres://geoanemia:geoanemia@localhost:5440/geoanemia
pytest                      # usa config.settings.test (--reuse-db)
pytest geoanemia_back/survey/
pytest -k nombre_del_test
docker rm -f pg-test
```

En GitHub, `tests.yml` hace lo mismo con servicios Postgres y Redis en cada PR y push.

Calidad de código: `ruff check .` y `mypy geoanemia_back`.

---

## 13. Seguridad: qué está resuelto y qué vigilar

Resuelto por el nuevo despliegue:

* `DEBUG=False`, `DJANGO_SECRET_KEY` obligatoria y aleatoria, sin valores por defecto en el código.
* Postgres, Redis y Flower **no** se publican a Internet.
* Sin superusuario ni contraseña fijos: el admin sale de variables de entorno / contraseña aleatoria.
* Los `.env` reales no se versionan (solo `*.example`); permisos `600`; la imagen Docker no los incluye (`.dockerignore`).
* Contenedores con `no-new-privileges`, reinicio automático (`unless-stopped`), logs con rotación.
* En modo dominio: HTTPS automático, redirección, HSTS y cookies seguras.

A vigilar:

* **Modo IP = HTTP sin cifrar**: las contraseñas y tokens viajan en claro. Es una etapa de
  transición; migre a dominio + HTTPS cuanto antes.
* Los archivos de `/media/` se sirven **sin autenticación** (como antes). Incluyen los de
  `information` y las importaciones (`imports/original`, `imports/errors`), que pueden contener
  datos de pacientes. Mientras no se sirvan mediante una vista autenticada o S3 con URL firmadas,
  trate las rutas como públicas.
* Rote los secretos que alguna vez estuvieron en git (ver sección 8, punto 7).
* Mantenga actualizado el sistema operativo y las imágenes (`./deploy.sh --pull` reconstruye).
* Restrinja el puerto 22 del Security Group a sus IPs y use claves SSH, no contraseñas.
