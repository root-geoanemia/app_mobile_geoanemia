# ==============================
# Configuración
# ==============================

SERVICE = django_default
COMPOSE = docker compose
RUN = $(COMPOSE) run --rm $(SERVICE)
EXEC = $(COMPOSE) exec $(SERVICE)
MANAGE = python manage.py

.DEFAULT_GOAL := help

# ==============================
# Ayuda
# ==============================

help:
	@echo "Comandos disponibles:"
	@echo ""
	@echo "  make up                -> Levanta los contenedores"
	@echo "  make build             -> Levanta con build"
	@echo "  make down              -> Detiene contenedores"
	@echo "  make restart           -> Reinicia contenedores"
	@echo ""
	@echo "  make shell             -> Shell del contenedor"
	@echo "  make bash              -> Bash dentro del contenedor"
	@echo "  make dbshell           -> DB Shell"
	@echo ""
	@echo "  make migrate           -> Ejecuta migrate"
	@echo "  make makemigrations    -> Ejecuta makemigrations"
	@echo "  make createsuperuser   -> Crea superusuario"
	@echo ""
	@echo "  make manage cmd='check'   -> Ejecuta cualquier comando manage.py"
	@echo "  make restore file=backup.json -> Restaurar loaddata"
	@echo ""

# ==============================
# Docker
# ==============================

up:
	$(COMPOSE) up

build:
	$(COMPOSE) up --build

down:
	$(COMPOSE) down

restart:
	$(COMPOSE) down && $(COMPOSE) up -d

# ==============================
# Shells
# ==============================

shell:
	$(RUN) $(MANAGE) shell

bash:
	$(RUN) bash

dbshell:
	$(RUN) $(MANAGE) dbshell

# ==============================
# Django
# ==============================

migrate:
	$(RUN) $(MANAGE) migrate

makemigrations:
	$(RUN) $(MANAGE) makemigrations

createsuperuser:
	$(RUN) $(MANAGE) createsuperuser

collectstatic:
	$(RUN) $(MANAGE) collectstatic --noinput

# Comando dinámico
manage:
	@if [ -z "$(cmd)" ]; then \
		echo "❌ Debes pasar un comando: make manage cmd='check'"; \
		exit 1; \
	fi
	$(RUN) $(MANAGE) $(cmd)

# ==============================
# Restaurar Backup
# ==============================

restore:
	@if [ -z "$(file)" ]; then \
		echo "❌ Uso: make restore file=backup.json"; \
		exit 1; \
	fi
	$(RUN) $(MANAGE) loaddata $(file)

# ==============================
# Calidad de código
# ==============================

lint:
	pre-commit run --all-files

format:
	pre-commit run --all-files