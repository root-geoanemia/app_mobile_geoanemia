# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

### Development Server
```bash
# Run the dev server (requires .env or environment variables set)
python manage.py runserver

# With Docker (recommended for local dev — includes Postgres, Redis, Celery)
docker-compose -f docker-compose.local.yml up
```

### Database
```bash
python manage.py migrate
python manage.py makemigrations
python manage.py createsuperuser
```

### Tests
```bash
pytest                              # Run all tests
pytest geoanemia_back/survey/       # Run tests for a specific app
pytest -k test_name                 # Run a single test by name
coverage run -m pytest && coverage html   # With coverage report
```

### Linting & Type Checks
```bash
ruff check .                        # Lint
ruff check . --fix                  # Auto-fix lint issues
mypy geoanemia_back                 # Type checking
```

### Celery
```bash
celery -A config.celery_app worker -l info    # Worker
celery -A config.celery_app beat              # Scheduler
```

## Architecture

### Project Layout
This is a **Cookiecutter Django** project. Django application code lives in `geoanemia_back/`, configuration in `config/`.

- `config/settings/` — Split settings: `base.py`, `local.py`, `production.py`, `test.py`
- `config/api_router.py` — All DRF router registrations in one place
- `config/websocket.py` — Django Channels routing
- `geoanemia_back/util/` — Shared base classes and utilities

### Local Apps
| App | Purpose |
|-----|---------|
| `users` | Custom `User` model (Nurse/Patient/Admin), JWT auth, signup/login API |
| `survey` | Core domain: Forms, Questions, Answers, FormResponses, bulk import/export |
| `information` | Informational content and events |
| `treatments` | Treatment records |

### Key Design Patterns

**BaseModel** (`geoanemia_back/util/basemodel.py`): Abstract model inherited by everything. Provides `is_active`, `order`, `uuid`, and `history` (django-simple-history) plus timestamps from `TimeStampedModel`.

**User model** (`geoanemia_back/users/models.py`): Single `User` model with `user_type` field (`NURSE`, `PATIENT`, `ADMIN`, `GUEST`). Login is by **email** (not username). `username` stores DNI/document number. `patient_identifier` is auto-generated from initials+DNI+birthdate. `PatientProxy` and `NurseProxy` are proxy models for admin separation.

**Survey domain** (`geoanemia_back/survey/`): The most complex app.
- `Form` → `Question` → `QuestionOption` (hierarchical form builder)
- `FormResponse` links a nurse (`user`) and a patient (`patient`) to a `Form`
- `Answer` stores each individual question response within a `FormResponse`
- Question types: `list`, `number`, `text`, `date`, `datetime`, `calculated`, `url`
- Calculated question types: `AGE_IN_MONTHS`, `BMI`, `ANEMIA_RISK`
- Questions support conditional visibility (`depends_on_question` / `visible_if_option`)
- Question `save()` auto-handles ordering (insert-at-position or append)
- `FormImportTask` tracks async bulk import jobs (Excel/CSV/JSON via Celery)

**Service layer** (`survey/services/`): Business logic is extracted into service modules rather than fat models/views:
- `question_validators.py`, `answer_validators.py`, `option_validators.py` — called from model `clean()`
- `form_response_service.py`, `question_service.py`, `export_service.py`, `import_service.py`
- `exports/` — Strategy pattern for export formats
- `imports/` — Row-level validation and readers

**API structure**: Each app has `api/views/` (ViewSets) and `api/serializers/` subdirectories.

### Authentication
- JWT via `djangorestframework-simplejwt` (24h access token)
- Login endpoint: `POST /api/users/login/` — returns `access` + `refresh` tokens
- `IsAdmin` custom permission in `geoanemia_back/util/permissions.py`

### Real-time
- Django Channels + Redis for WebSocket support
- `ImportProgressConsumer` pushes bulk import progress to authenticated users via per-user channel groups (`user_{id}_imports`)

### Settings & Environment
Settings are read via `django-environ`. Key env vars:
- `DATABASE_URL` — PostgreSQL connection string
- `REDIS_URL` — Redis (used for Celery broker, results, and Channels layer)
- `DJANGO_SECRET_KEY`, `DJANGO_DEBUG`, `DJANGO_ALLOWED_HOSTS`
- `DJANGO_READ_DOT_ENV_FILE=True` to load `.env` automatically

Test settings use `--reuse-db` (pytest-django) for faster runs.
