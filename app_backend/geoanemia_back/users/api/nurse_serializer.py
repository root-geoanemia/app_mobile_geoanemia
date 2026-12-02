from rest_framework import serializers
from django.contrib.auth import get_user_model

User = get_user_model()

class NurseComboSerializer(serializers.ModelSerializer):
    """Serializer ligero para llenar combos/selects en el frontend."""
    full_name = serializers.CharField(source='get_full_name', read_only=True)

    class Meta:
        model = User
        fields = ['id', 'username', 'full_name', 'email'] # username es tu DNI