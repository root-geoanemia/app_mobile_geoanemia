from rest_framework import viewsets
from django.contrib.auth import get_user_model
from geoanemia_back.util.permissions import IsAdmin
from geoanemia_back.users.api.nurse_serializer import NurseComboSerializer

User = get_user_model()

class NurseListViewSet(viewsets.ReadOnlyModelViewSet):
    """
    API exclusiva para Administradores.
    Devuelve la lista de enfermeras activas para usar en filtros.
    """
    permission_classes = [IsAdmin]
    serializer_class = NurseComboSerializer
    
    # Desactivamos la paginación para que el frontend reciba toda la lista de un golpe para su Select
    pagination_class = None 

    def get_queryset(self):
        return User.objects.filter(
            user_type=User.UserType.NURSE, 
            is_active=True
        ).order_by('last_name', 'first_name')