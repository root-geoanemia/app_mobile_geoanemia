# geoanemia_back/util/permissions.py

from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import AuthenticationFailed
from rest_framework.exceptions import PermissionDenied
from rest_framework.permissions import BasePermission
from rest_framework_simplejwt.authentication import JWTAuthentication
from rest_framework_simplejwt.exceptions import InvalidToken
from rest_framework_simplejwt.exceptions import TokenError
from geoanemia_back.users.models import User

class JWTPermission(BasePermission):
    def has_permission(self, request, view):
        auth_header = request.headers.get("Authorization", "")
        if not auth_header:
            return False

        parts = auth_header.split()
        if len(parts) < 2:  # "Bearer" sin token u otro header mal formado
            return False

        try:
            token = parts[1]
            user = self.get_user_from_token(token)
            if user:
                request.user = user
                return True
        except (InvalidToken, TokenError, AuthenticationFailed):
            return False

        return False

    def get_user_from_token(self, token):
        jwt_auth = JWTAuthentication()
        default_detail = "Invalid Token"
        try:
            validated_token = jwt_auth.get_validated_token(token)
            user_id = validated_token.get("user_id")
            return self.get_user(user_id)
        except (InvalidToken, TokenError):
            raise AuthenticationFailed(default_detail) from None

    def get_user(self, user_id):
        default_detail = "User does not exist"
        try:
            return User.objects.get(id=user_id, is_active=True)
        except User.DoesNotExist:
            raise AuthenticationFailed(default_detail) from None

class IsRole(JWTPermission):
    # 1. CAMBIO CLAVE: Ahora es una tupla/lista en lugar de un solo string
    allowed_role_attributes = () 
    error_message = _("You do not have permission to perform this action.")

    def has_permission(self, request, view):
        super().has_permission(request, view) 
        if not request.user.is_authenticated:
            return False

        # 2. Iteramos sobre los roles permitidos. Si cumple UNO, lo dejamos pasar.
        if self.allowed_role_attributes:
            for role_attr in self.allowed_role_attributes:
                if hasattr(request.user, role_attr) and getattr(request.user, role_attr):
                    return True

        if request.user.is_superuser:
            return True

        raise PermissionDenied(self.error_message)

class IsPatient(IsRole):
    allowed_role_attributes = ("is_patient",)
    error_message = _("Solo los pacientes tienen permiso para realizar esta acción.")

class IsNurse(IsRole):
    allowed_role_attributes = ("is_nurse",)
    error_message = _("Solo las enfermeras tienen permiso para realizar esta acción.")

class IsAdmin(IsRole):
    allowed_role_attributes = ("is_admin",)
    error_message = _("Solo los administradores tienen permiso para realizar esta acción.")

class IsNurseOrAdmin(IsRole):
    allowed_role_attributes = ("is_nurse", "is_admin")
    error_message = _("Solo las enfermeras o administradores tienen permiso para realizar esta acción.")