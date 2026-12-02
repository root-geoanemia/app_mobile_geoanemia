from django import forms
from django.contrib.auth import forms as admin_forms
from django.contrib.auth import get_user_model
from django.utils.translation import gettext_lazy as _

User = get_user_model()

class UserChangeForm(admin_forms.UserChangeForm):
    class Meta(admin_forms.UserChangeForm.Meta):
        model = User

class UserCreationForm(admin_forms.UserCreationForm):
    # --- CORRECCIÓN AQUÍ: Usar nombres estándar de Django (password1 y password2) ---
    password1 = forms.CharField(
        label=_("Contraseña"),
        strip=False,
        widget=forms.PasswordInput(attrs={"autocomplete": "new-password"}),
        help_text=admin_forms.password_validation.password_validators_help_text_html(),
    )
    password2 = forms.CharField(
        label=_("Confirmar contraseña"),
        strip=False,
        widget=forms.PasswordInput(attrs={"autocomplete": "new-password"}),
    )

    username = forms.CharField(
        label=_("Nombre de usuario / DNI"),
        required=False,
        max_length=150,
        widget=forms.TextInput,
        help_text=_("Opcional. DNI o identificador único. Si se deja vacío, será NULL."),
    )

    license_number_text = forms.CharField(
        label=_("Número de Licencia"),
        required=False, 
        max_length=50,
        help_text=_("Obligatorio si el usuario es Enfermero(a)."),
    )

    class Meta(admin_forms.UserCreationForm.Meta):
        model = User
        fields = (
            "user_type",
            "email",
            "username",
            "first_name",
            "last_name",
            "license_number_text",
            "password1", # <--- Agregamos al Meta
            "password2", # <--- Agregamos al Meta
        )

    # ... (Tus métodos clean_username, clean_email y clean siguen IGUAL) ...
    def clean_username(self):
        username = self.cleaned_data.get("username")
        if not username:
            return None
        if User.objects.filter(username=username).exists():
            raise forms.ValidationError(_("Ya existe un usuario con este nombre de usuario."))
        return username

    def clean_email(self):
        email = self.cleaned_data.get("email")
        user_type = self.cleaned_data.get("user_type")
        if not email:
            if user_type in [User.UserType.ADMIN, User.UserType.NURSE]:
                raise forms.ValidationError(_("El correo es obligatorio para Administradores y Enfermeras."))
            return None
        if User.objects.filter(email=email).exists():
            raise forms.ValidationError(_("Este correo electrónico ya está registrado."))
        return email

    def clean(self):
        cleaned_data = super().clean()
        user_type = cleaned_data.get("user_type")
        license_text = cleaned_data.get("license_number_text")

        if user_type == User.UserType.NURSE and not license_text:
            self.add_error(
                "license_number_text",
                _("El número de licencia es obligatorio para los enfermeros(as)."),
            )
        
        # Mantén el debug si quieres, o quítalo si ya confías
        if self.errors:
            print(f"\n❌ ERRORES DETECTADOS: {self.errors}\n")

        return cleaned_data