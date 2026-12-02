# ruff: noqa: E501
from .base import *  # noqa: F403
from .base import DATABASES
from .base import INSTALLED_APPS
from .base import REDIS_URL
from .base import SPECTACULAR_SETTINGS
from .base import env

# GENERAL
# ------------------------------------------------------------------------------
# Toda la configuracion se controla por variables de entorno. Ver
# .envs/.production/.django.example, .envs/.production/.stack.example
# y docs/MANUAL_BACKEND.md.


def _opt(name: str, default: str = "") -> str:
    """Variable de entorno opcional; una variable vacia cuenta como no definida."""
    return (env.str(name, default="") or "").strip() or default


def _opt_list(name: str, default: list[str]) -> list[str]:
    raw = _opt(name)
    return [item.strip() for item in raw.split(",") if item.strip()] if raw else default


DEBUG = False
# https://docs.djangoproject.com/en/dev/ref/settings/#secret-key
# Obligatoria: sin DJANGO_SECRET_KEY la aplicacion no arranca.
SECRET_KEY = env("DJANGO_SECRET_KEY")

# Modo de despliegue: "ip" (HTTP sobre la IP publica) o "domain" (HTTPS con
# dominio + Let's Encrypt). Lo escribe deploy.sh en .envs/.production/.stack.
DEPLOY_MODE = _opt("DEPLOY_MODE", "ip")
DOMAIN = _opt("DOMAIN")
PUBLIC_IP = _opt("PUBLIC_IP")
HTTP_PORT = _opt("HTTP_PORT", "80")
LEGACY_PORT = _opt("LEGACY_PORT", "8000")
ALLOW_IP_ACCESS = env.bool("ALLOW_IP_ACCESS", default=False)
USE_HTTPS = DEPLOY_MODE == "domain" and bool(DOMAIN)
_IP_ACCESS = DEPLOY_MODE == "ip" or ALLOW_IP_ACCESS

# https://docs.djangoproject.com/en/dev/ref/settings/#allowed-hosts
_default_hosts = ["localhost", "127.0.0.1"]
if DOMAIN:
    _default_hosts.append(DOMAIN)
if PUBLIC_IP and _IP_ACCESS:
    _default_hosts.append(PUBLIC_IP)
ALLOWED_HOSTS = _opt_list("DJANGO_ALLOWED_HOSTS", _default_hosts)

# https://docs.djangoproject.com/en/dev/ref/settings/#csrf-trusted-origins
_default_origins = []
if USE_HTTPS:
    _default_origins.append(f"https://{DOMAIN}")
if PUBLIC_IP and _IP_ACCESS:
    _default_origins.append(f"http://{PUBLIC_IP}")
    _default_origins.extend(
        f"http://{PUBLIC_IP}:{port}"
        for port in sorted({HTTP_PORT, LEGACY_PORT})
        if port != "80"
    )
CSRF_TRUSTED_ORIGINS = _opt_list("DJANGO_CSRF_TRUSTED_ORIGINS", _default_origins)

# DATABASES
# ------------------------------------------------------------------------------
# Con ASGI las conexiones persistentes no se recomiendan; 0 = cerrar por request.
DATABASES["default"]["CONN_MAX_AGE"] = env.int("CONN_MAX_AGE", default=0)

# CACHES
# ------------------------------------------------------------------------------
CACHES = {
    "default": {
        "BACKEND": "django_redis.cache.RedisCache",
        "LOCATION": REDIS_URL,
        "OPTIONS": {
            "CLIENT_CLASS": "django_redis.client.DefaultClient",
            # Mimicking memcache behavior.
            # https://github.com/jazzband/django-redis#memcached-exceptions-behavior
            "IGNORE_EXCEPTIONS": True,
        },
    },
}

# SECURITY
# ------------------------------------------------------------------------------
# Traefik (unico punto de entrada) sobrescribe X-Forwarded-Proto con el esquema real.
# https://docs.djangoproject.com/en/dev/ref/settings/#secure-proxy-ssl-header
SECURE_PROXY_SSL_HEADER = ("HTTP_X_FORWARDED_PROTO", "https")
# En modo dominio la redireccion HTTP->HTTPS la hace Traefik; Django la refuerza salvo
# que se permita tambien el acceso por IP (HTTP), donde redirigir romperia la app movil.
# https://docs.djangoproject.com/en/dev/ref/settings/#secure-ssl-redirect
SECURE_SSL_REDIRECT = env.bool(
    "DJANGO_SECURE_SSL_REDIRECT",
    default=USE_HTTPS and not ALLOW_IP_ACCESS,
)
# Cookies seguras solo si se sirve por HTTPS (en modo IP no se enviarian por http).
# https://docs.djangoproject.com/en/dev/ref/settings/#session-cookie-secure
SESSION_COOKIE_SECURE = USE_HTTPS
# https://docs.djangoproject.com/en/dev/ref/settings/#csrf-cookie-secure
CSRF_COOKIE_SECURE = USE_HTTPS
if USE_HTTPS:
    SESSION_COOKIE_NAME = "__Secure-sessionid"
    CSRF_COOKIE_NAME = "__Secure-csrftoken"
# https://docs.djangoproject.com/en/dev/ref/settings/#secure-hsts-seconds
# Empieza con 1 hora; cuando el HTTPS este probado subir a 31536000 (1 anio).
SECURE_HSTS_SECONDS = env.int(
    "DJANGO_SECURE_HSTS_SECONDS",
    default=3600 if USE_HTTPS else 0,
)
# https://docs.djangoproject.com/en/dev/ref/settings/#secure-hsts-include-subdomains
SECURE_HSTS_INCLUDE_SUBDOMAINS = env.bool(
    "DJANGO_SECURE_HSTS_INCLUDE_SUBDOMAINS",
    default=False,
)
# https://docs.djangoproject.com/en/dev/ref/settings/#secure-hsts-preload
SECURE_HSTS_PRELOAD = env.bool("DJANGO_SECURE_HSTS_PRELOAD", default=False)
# https://docs.djangoproject.com/en/dev/ref/middleware/#x-content-type-options-nosniff
SECURE_CONTENT_TYPE_NOSNIFF = env.bool(
    "DJANGO_SECURE_CONTENT_TYPE_NOSNIFF",
    default=True,
)
SECURE_REFERRER_POLICY = "same-origin"

# STATIC & MEDIA
# ------------------------------------------------------------------------------
# Por defecto los archivos subidos (media) se guardan en el disco local (volumen
# docker) y los sirve nginx en /media/. Con USE_S3=true se usa Amazon S3.
USE_S3 = env.bool("USE_S3", default=False)
STORAGES = {
    "default": {"BACKEND": "django.core.files.storage.FileSystemStorage"},
    "staticfiles": {
        "BACKEND": "whitenoise.storage.CompressedManifestStaticFilesStorage",
    },
}
if USE_S3:
    # https://django-storages.readthedocs.io/en/latest/backends/amazon-S3.html#settings
    AWS_ACCESS_KEY_ID = env("DJANGO_AWS_ACCESS_KEY_ID")
    AWS_SECRET_ACCESS_KEY = env("DJANGO_AWS_SECRET_ACCESS_KEY")
    AWS_STORAGE_BUCKET_NAME = env("DJANGO_AWS_STORAGE_BUCKET_NAME")
    AWS_QUERYSTRING_AUTH = False
    _AWS_EXPIRY = 60 * 60 * 24 * 7
    AWS_S3_OBJECT_PARAMETERS = {
        "CacheControl": f"max-age={_AWS_EXPIRY}, s-maxage={_AWS_EXPIRY}, must-revalidate",
    }
    AWS_S3_MAX_MEMORY_SIZE = env.int(
        "DJANGO_AWS_S3_MAX_MEMORY_SIZE",
        default=100_000_000,  # 100MB
    )
    AWS_S3_REGION_NAME = _opt("DJANGO_AWS_S3_REGION_NAME") or None
    AWS_S3_CUSTOM_DOMAIN = _opt("DJANGO_AWS_S3_CUSTOM_DOMAIN") or None
    aws_s3_domain = AWS_S3_CUSTOM_DOMAIN or f"{AWS_STORAGE_BUCKET_NAME}.s3.amazonaws.com"
    STORAGES["default"] = {
        "BACKEND": "storages.backends.s3.S3Storage",
        "OPTIONS": {"location": "media", "file_overwrite": False},
    }
    MEDIA_URL = f"https://{aws_s3_domain}/media/"

# EMAIL
# ------------------------------------------------------------------------------
# https://docs.djangoproject.com/en/dev/ref/settings/#default-from-email
DEFAULT_FROM_EMAIL = env(
    "DJANGO_DEFAULT_FROM_EMAIL",
    default="Geoanemia-back <noreply@geoanemia.com>",
)
# https://docs.djangoproject.com/en/dev/ref/settings/#server-email
SERVER_EMAIL = env("DJANGO_SERVER_EMAIL", default=DEFAULT_FROM_EMAIL)
# https://docs.djangoproject.com/en/dev/ref/settings/#email-subject-prefix
EMAIL_SUBJECT_PREFIX = env(
    "DJANGO_EMAIL_SUBJECT_PREFIX",
    default="[Geoanemia-back] ",
)
ACCOUNT_EMAIL_SUBJECT_PREFIX = EMAIL_SUBJECT_PREFIX

# Orden de preferencia: SendGrid (SENDGRID_API_KEY) > SMTP (EMAIL_HOST) > consola.
# Sin ninguno configurado los correos se escriben en el log (no se envian).
if _opt("SENDGRID_API_KEY"):
    # https://anymail.readthedocs.io/en/stable/esps/sendgrid/
    INSTALLED_APPS += ["anymail"]
    EMAIL_BACKEND = "anymail.backends.sendgrid.EmailBackend"
    ANYMAIL = {
        "SENDGRID_API_KEY": _opt("SENDGRID_API_KEY"),
        "SENDGRID_API_URL": _opt("SENDGRID_API_URL", "https://api.sendgrid.com/v3/"),
    }
elif _opt("EMAIL_HOST"):
    EMAIL_BACKEND = "django.core.mail.backends.smtp.EmailBackend"
    EMAIL_HOST = _opt("EMAIL_HOST")
    EMAIL_PORT = env.int("EMAIL_PORT", default=587)
    EMAIL_HOST_USER = _opt("EMAIL_HOST_USER")
    EMAIL_HOST_PASSWORD = _opt("EMAIL_HOST_PASSWORD")
    EMAIL_USE_TLS = env.bool("EMAIL_USE_TLS", default=True)
else:
    EMAIL_BACKEND = "django.core.mail.backends.console.EmailBackend"

# ADMIN
# ------------------------------------------------------------------------------
# Debe terminar en "/". Ojo: config/urls.py tambien publica admin/backup/download/.
ADMIN_URL = _opt("DJANGO_ADMIN_URL", "admin/")


# LOGGING
# ------------------------------------------------------------------------------
# https://docs.djangoproject.com/en/dev/ref/settings/#logging
# Todo va a stdout (docker logs). mail_admins solo envia correo si hay un backend
# real configurado; con el backend de consola escribe el correo en el log.
LOGGING = {
    "version": 1,
    "disable_existing_loggers": False,
    "filters": {"require_debug_false": {"()": "django.utils.log.RequireDebugFalse"}},
    "formatters": {
        "verbose": {
            "format": "%(levelname)s %(asctime)s %(module)s %(process)d %(thread)d %(message)s",
        },
    },
    "handlers": {
        "mail_admins": {
            "level": "ERROR",
            "filters": ["require_debug_false"],
            "class": "django.utils.log.AdminEmailHandler",
        },
        "console": {
            "level": "DEBUG",
            "class": "logging.StreamHandler",
            "formatter": "verbose",
        },
    },
    "root": {"level": "INFO", "handlers": ["console"]},
    "loggers": {
        "django.request": {
            "handlers": ["mail_admins"],
            "level": "ERROR",
            "propagate": True,
        },
        "django.security.DisallowedHost": {
            "level": "ERROR",
            "handlers": ["console", "mail_admins"],
            "propagate": True,
        },
    },
}

# django-rest-framework
# -------------------------------------------------------------------------------
# Tools that generate code samples can use SERVERS to point to the correct domain
if USE_HTTPS:
    _api_url = f"https://{DOMAIN}"
elif PUBLIC_IP:
    _api_url = f"http://{PUBLIC_IP}" + ("" if HTTP_PORT == "80" else f":{HTTP_PORT}")
else:
    _api_url = "http://localhost"
SPECTACULAR_SETTINGS["SERVERS"] = [
    {"url": _api_url, "description": "Production server"},
]
# Your stuff...
# ------------------------------------------------------------------------------
