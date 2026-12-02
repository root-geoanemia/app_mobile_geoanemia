from django.contrib.auth.hashers import check_password
from rest_framework import status
from rest_framework.decorators import action
from rest_framework.mixins import ListModelMixin
from rest_framework.mixins import RetrieveModelMixin
from rest_framework.mixins import UpdateModelMixin
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.viewsets import GenericViewSet
from rest_framework_simplejwt.tokens import RefreshToken
from datetime import datetime
from geoanemia_back.users.models import User
from geoanemia_back.util.permissions import IsAdmin
from geoanemia_back.survey.models import Question,Form
from .serializers import LoginSerializer
from .serializers import ProfileSerializer
from .serializers import SignupSerializer
from .serializers import UserSerializer


class UserViewSet(RetrieveModelMixin, ListModelMixin, UpdateModelMixin, GenericViewSet):
    queryset = User.objects.all()
    lookup_field = "pk"

    def get_serializer_class(self):
        if self.action == "login":
            return LoginSerializer
        if self.action == "signup":
            return SignupSerializer
        if self.action == "profile":
            return ProfileSerializer
        return UserSerializer

    def get_queryset(self, *args, **kwargs):
        assert isinstance(self.request.user.id, int)
        return self.queryset.filter(id=self.request.user.id)

    def get_permissions(self):
        """Define permisos dinámicamente según la acción"""
        if self.action in ["login", "signup","base"]:
            return [AllowAny()]  # Cualquiera puede loguearse
        return [IsAdmin()]

    @action(detail=False)
    def me(self, request):
        serializer = self.get_serializer(request.user, context={"request": request})
        return Response(status=status.HTTP_200_OK, data=serializer.data)

    @action(detail=False, methods=["post"])
    def login(self, request):
        serializer = self.get_serializer(data=request.data)
        if not serializer.is_valid(raise_exception=True):
            return Response(status=status.HTTP_400_BAD_REQUEST, data=serializer.errors)
        try:
            user = User.objects.get(email=serializer.validated_data["email"])
        except User.DoesNotExist:
            return Response(
                status=status.HTTP_400_BAD_REQUEST,
                data={"error": "Invalid credentials"},
            )
        if not user.is_active or not check_password(serializer.validated_data["password"], user.password):
            return Response(
                status=status.HTTP_400_BAD_REQUEST,
                data={"error": "Invalid credentials"},
            )
        refresh = RefreshToken.for_user(user)
        return Response(
            {
                "refresh": str(refresh),
                "access": str(refresh.access_token),
                "user_type": user.user_type,
            },
            status=status.HTTP_200_OK,
        )

    @action(detail=False, methods=["post"])
    def signup(self, request):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = serializer.save()

        refresh = RefreshToken.for_user(user)
        return Response(
            status=status.HTTP_201_CREATED,
            data={"refresh": str(refresh), "access": str(refresh.access_token)},
        )

    @action(detail=False, methods=["get", "put"])
    def profile(self, request):
        user = request.user
        if request.method == "GET":
            serializer = ProfileSerializer(user)
            return Response(serializer.data, status=status.HTTP_200_OK)

        if request.method == "PUT":
            serializer = ProfileSerializer(user, data=request.data, partial=True)
            if serializer.is_valid():
                serializer.save()
                return Response(serializer.data, status=status.HTTP_200_OK)
            return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

        # 👇 Agregar un retorno explícito en caso de que no sea GET ni PUT
        return Response(
            {"error": "Método no permitido"},
            status=status.HTTP_405_METHOD_NOT_ALLOWED,
        )


    @action(detail=False, methods=["get"], url_path="base")
    def base(self, request):
        current_year = datetime.now().year
        data = {
            'months': [
                (1, 'Enero'),
                (2, 'Febrero'),
                (3, 'Marzo'),
                (4, 'Abril'),
                (5, 'Mayo'),
                (6, 'Junio'),
                (7, 'Julio'),
                (8, 'Agosto'),
                (9, 'Septiembre'),
                (10, 'Octubre'),
                (11, 'Noviembre'),
                (12, 'Diciembre')
            ],
            'years': list(range(1990, current_year + 1))
        }
        data['general']=self.get_optional_question_options_by_form(1)
        return Response(data, status=status.HTTP_200_OK)

    def get_optional_question_options_by_form(self, form_id):
        """
        Obtiene las opciones de todas las preguntas opcionales (no requeridas)
        de un formulario, agrupadas por el texto de la pregunta.
        """
        try:
            questions_with_options = Question.objects.filter(
                form__id=form_id,
                type_question='list',
                is_required=False
            ).prefetch_related('options')

            result_dict = {}

            for question in questions_with_options:
                # Obtenemos los 'option_text' en lugar de los 'value'
                option_values = [option.option_text for option in question.options.all()]
                
                # --- CAMBIO CLAVE AQUÍ ---
                # Usa el texto de la pregunta como clave y asigna directamente la lista de opciones.
                result_dict[question.question_text] = option_values
                
            return result_dict

        except Form.DoesNotExist:
            # Manejo de errores
            print(f"Error: El formulario con ID {form_id} no fue encontrado.")
            return {}
        except Exception as e:
            # Manejo de errores
            print(f"Ocurrió un error: {e}")
            return {}