import random
from calendar import monthrange
from datetime import datetime
from datetime import timedelta

from django.utils.timezone import make_aware
from rest_framework import status
from rest_framework import viewsets
from rest_framework.decorators import action
from rest_framework.permissions import AllowAny
from rest_framework.response import Response

from geoanemia_back.information.api.serializers.information_serializer import (
    EventSerializer,
)
from geoanemia_back.information.api.serializers.information_serializer import (
    InformationSerializer,
)
from geoanemia_back.survey.models import Question
from geoanemia_back.information.models import Event
from geoanemia_back.information.models import Information
from geoanemia_back.util.mixins.globals import GlobalSearchMixin
from geoanemia_back.util.permissions import IsAdmin


class PublicReadAdminWriteMixin:
    """Lectura pública (list/retrieve/acciones GET); escritura solo administradores."""

    public_actions = ("list", "retrieve")

    def get_permissions(self):
        if self.action in self.public_actions or self.request.method in ("GET", "HEAD", "OPTIONS"):
            return [AllowAny()]
        return [IsAdmin()]

class InformationViewSet(PublicReadAdminWriteMixin, GlobalSearchMixin, viewsets.ModelViewSet):
    queryset = Information.objects.all()
    serializer_class = InformationSerializer
    lookup_field = "pk"
    permission_classes = [AllowAny]

    def perform_create(self, serializer):
        """Permite personalizar la creación del objeto si es necesario"""
        serializer.save()

    def perform_update(self, serializer):
        """Permite personalizar la actualización del objeto si es necesario"""
        serializer.save()


class EventViewSet(PublicReadAdminWriteMixin, GlobalSearchMixin, viewsets.ModelViewSet):
    queryset = Event.objects.all()
    serializer_class = EventSerializer
    lookup_field = "pk"
    permission_classes = [AllowAny]

    def perform_create(self, serializer):
        """Permite personalizar la creación del objeto si es necesario"""
        serializer.save()

    def perform_update(self, serializer):
        """Permite personalizar la actualización del objeto si es necesario"""
        serializer.save()

    @action(detail=False, methods=["get"], url_path="by-date")
    def get_by_date(self, request):
        try:
            year = int(request.query_params.get("year"))
            month = request.query_params.get("month")
            day = request.query_params.get("day")

            month = int(month) if month else None
            day = int(day) if day else None
        except (TypeError, ValueError):
            return Response(
                {"detail": "Parámetros 'year', 'month' y/o 'day' inválidos."},
                status=status.HTTP_400_BAD_REQUEST,
            )

        try:
            if day and month:
                # Día específico
                start_date = make_aware(datetime(year, month, day))
                end_date = start_date + timedelta(days=1)
            elif month:
                # Mes completo
                start_date = make_aware(datetime(year, month, 1))
                if month == 12:
                    end_date = make_aware(datetime(year + 1, 1, 1))
                else:
                    end_date = make_aware(datetime(year, month + 1, 1))
            else:
                # Año completo
                start_date = make_aware(datetime(year, 1, 1))
                end_date = make_aware(datetime(year + 1, 1, 1))
        except Exception as e:
            return Response(
                {"detail": f"Error al construir fechas: {e!s}"},
                status=status.HTTP_400_BAD_REQUEST,
            )

        events = Event.objects.filter(
            start_datetime__gte=start_date,
            start_datetime__lt=end_date,
        )
        serializer = self.get_serializer(events, many=True)
        return Response(serializer.data)


class TestViewSet(viewsets.GenericViewSet):
    """
    Test viewset to check if the API is working.
    """

    queryset = Event.objects.all()
    serializer_class = EventSerializer
    permission_classes = [AllowAny]

    @action(detail=False, methods=["post"], url_path="generate-events")
    def generate_events(self, request):
        try:
            year = int(request.query_params.get("year"))
            month = int(request.query_params.get("month"))
        except (TypeError, ValueError):
            return Response(
                {
                    "detail": "Parámetros 'year' y 'month' son requeridos y deben ser enteros.",
                },
                status=status.HTTP_400_BAD_REQUEST,
            )

        # Lista de doctores
        doctors = [
            "Dr. Andrés Salas",
            "Dra. Juana Ramos",
            "Dr. Miguel Cárdenas",
            "Dra. Carla Paredes",
            "Dr. Juan Pérez",
            "Dra. Ana Torres",
            "Dr. Hugo Romero",
            "Dra. Silvia Vela",
            "Dr. Daniel López",
            "Dra. Mariela Sánchez",
        ]

        # Lista de especialidades
        specialties = [
            "Cardiología",
            "Oftalmología",
            "Pediatría",
            "Ginecología",
            "Endocrinología",
            "Dermatología",
            "Neurología",
            "Gastroenterología",
            "Nefrología",
            "Traumatología",
        ]

        num_days = monthrange(year, month)[1]
        created_count = 0

        for day in range(1, num_days + 1):
            num_events = random.randint(3, 5)
            hour = 6  # Start hour for the day

            for _ in range(num_events):
                start = datetime(year, month, day, hour)
                duration = random.randint(1, 2)
                end = start + timedelta(hours=duration)

                # Decidir si es cita médica o reunión
                if random.random() < 0.7:  # 70% probabilidad de ser cita médica
                    doctor = random.choice(doctors)
                    specialty = random.choice(specialties)
                    title = f"Cita con paciente de {specialty} - {doctor}"
                    description = (
                        f"Consulta médica en {specialty} con el especialista {doctor}"
                    )
                else:
                    doctor1, doctor2 = random.sample(doctors, 2)
                    title = f"Reunión entre {doctor1} y {doctor2}"
                    description = (
                        f"Reunión médica entre los doctores {doctor1} y {doctor2}"
                    )

                Event.objects.create(
                    title=title,
                    description=description,
                    location="Centro Médico Principal",
                    start_datetime=make_aware(start),
                    end_datetime=make_aware(end),
                )
                hour = end.hour + 1  # siguiente cita después de un pequeño descanso
                created_count += 1

        return Response(
            {
                "message": f"Se generaron {created_count} eventos para el mes {month}/{year}.",
            },
        )

    @action(detail=False, methods=["post"], url_path="generate-default-info")
    def generate_information(self, request):
        # Eliminar todo lo anterior
        Information.objects.all().delete()

        data = [
            {
                "title": "¿Qué es la anemia?",
                "description": (
                    "La anemia es una condición médica que se produce cuando el cuerpo no tiene suficientes glóbulos rojos sanos para transportar oxígeno "
                    "a los tejidos del cuerpo. Esto puede hacer que una persona se sienta cansada, débil o sin energía. La anemia puede ser temporal o crónica, "
                    "y puede variar en gravedad desde leve hasta grave. Es una de las afecciones más comunes en el mundo, especialmente en mujeres y niños."
                ),
                "url": "https://www.who.int/news-room/fact-sheets/detail/anaemia",
            },
            {
                "title": "Síntomas comunes de la anemia",
                "description": (
                    "Los síntomas de la anemia pueden variar dependiendo de su causa, pero los más comunes incluyen fatiga persistente, debilidad, palidez de piel, "
                    "mareos, dificultad para respirar y latidos cardíacos rápidos o irregulares. Algunas personas también pueden experimentar dolor de cabeza, "
                    "frialdad en las manos y los pies, o dificultad para concentrarse. Reconocer estos síntomas puede ayudar a buscar atención médica temprana."
                ),
                "url": "https://www.cdc.gov/nutrition/micronutrient-malnutrition/anemia.html",
            },
            {
                "title": "Causas principales de la anemia",
                "description": (
                    "La anemia puede ser causada por diversas razones, entre ellas: deficiencia de hierro (la más común), deficiencia de vitamina B12 o ácido fólico, "
                    "pérdida de sangre (por menstruaciones abundantes, úlceras o cirugías), o enfermedades crónicas como insuficiencia renal o cáncer. Determinar la causa "
                    "exacta es esencial para elegir el tratamiento adecuado."
                ),
                "url": "https://medlineplus.gov/anemia.html",
            },
            {
                "title": "Tipos de anemia",
                "description": (
                    "Existen diferentes tipos de anemia, cada una con causas y tratamientos distintos. Las más frecuentes son: anemia ferropénica (por deficiencia de hierro), "
                    "anemia megaloblástica (por deficiencia de B12 o ácido fólico), anemia hemolítica (por destrucción prematura de glóbulos rojos) y anemia aplásica "
                    "(cuando la médula ósea no produce suficientes células sanguíneas)."
                ),
                "url": "https://www.mayoclinic.org/es/diseases-conditions/anemia/symptoms-causes/syc-20351360",
            },
            {
                "title": "Diagnóstico de la anemia",
                "description": (
                    "El diagnóstico de anemia se realiza comúnmente mediante un análisis de sangre conocido como hemograma completo, que mide los niveles de hemoglobina "
                    "y hematocrito. Si los resultados indican anemia, pueden requerirse pruebas adicionales para identificar la causa, como niveles de hierro, vitamina B12, "
                    "ácido fólico o estudios de médula ósea en casos más graves."
                ),
                "url": "https://www.nhlbi.nih.gov/health/anemia",
            },
            {
                "title": "Alimentación rica en hierro",
                "description": (
                    "El hierro es un mineral esencial para la producción de glóbulos rojos. Consumir alimentos ricos en hierro como carnes rojas, hígado, legumbres, "
                    "espinaca, semillas, y cereales fortificados puede ayudar a prevenir y tratar la anemia. Además, consumir vitamina C junto con estos alimentos mejora "
                    "la absorción del hierro en el cuerpo."
                ),
                "url": "https://www.healthline.com/nutrition/iron-rich-plant-foods",
            },
            {
                "title": "Prevención de la anemia",
                "description": (
                    "La anemia se puede prevenir con una dieta balanceada que incluya hierro, ácido fólico y vitamina B12, especialmente en personas con riesgo elevado "
                    "como mujeres en edad fértil, embarazadas, niños y adultos mayores. Los chequeos médicos regulares y la suplementación en casos necesarios también son clave "
                    "para su prevención."
                ),
                "url": "https://www.who.int/elena/titles/bbc/iron-women-pregnancy/en/",
            },
            {
                "title": "Anemia en niños y adolescentes",
                "description": (
                    "La anemia puede afectar seriamente el desarrollo físico y mental de los niños y adolescentes. Las causas más comunes en este grupo son la alimentación deficiente "
                    "y el crecimiento acelerado. La detección temprana, la suplementación y una dieta adecuada pueden prevenir consecuencias a largo plazo."
                ),
                "url": "https://kidshealth.org/en/parents/anemia.html",
            },
            {
                "title": "Anemia durante el embarazo",
                "description": (
                    "Durante el embarazo, el cuerpo necesita más hierro para suministrar oxígeno tanto a la madre como al feto. La anemia en esta etapa puede aumentar el riesgo "
                    "de parto prematuro y bajo peso al nacer. Por eso, es fundamental el control prenatal con análisis regulares y, si es necesario, el uso de suplementos de hierro "
                    "y ácido fólico."
                ),
                "url": "https://www.cdc.gov/ncbddd/anemia/index.html",
            },
            {
                "title": "Recomendaciones finales para pacientes con anemia",
                "description": (
                    "Si padeces de anemia, sigue las recomendaciones médicas, toma los suplementos según indicación, mantén una dieta adecuada y evita bebidas que dificultan la "
                    "absorción de hierro como el café o té cerca de las comidas. Realiza controles periódicos y no suspendas el tratamiento por cuenta propia."
                ),
                "url": "https://www.who.int/health-topics/anaemia",
            },
        ]

        for item in data:
            Information.objects.create(
                title=item["title"],
                description=item["description"],
                url=item["url"],
            )

        return Response(
            {
                "message": "Se generaron 10 secciones informativas ampliadas sobre la anemia correctamente.",
            },
            status=status.HTTP_201_CREATED,
        )

    @action(detail=False, methods=["post"], url_path="put-all-question-not-required")
    def put_all_question_not_required(self, request):
        """
        Marks all questions as not required.
        URL: /api/information/put-all-question-not-required/
        """
        Question.objects.update(is_required=False)
        return Response(
            {
                "message": "Todas las preguntas han sido marcadas como no requeridas.",
            },
            status=status.HTTP_200_OK,
        )