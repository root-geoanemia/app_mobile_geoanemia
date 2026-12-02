from rest_framework import serializers

from geoanemia_back.information.models import Event
from geoanemia_back.information.models import Information


class InformationSerializer(serializers.ModelSerializer):
    class Meta:
        model = Information
        fields = "__all__"
        read_only_fields = ("created", "modified")


class EventSerializer(serializers.ModelSerializer):
    class Meta:
        model = Event
        fields = "__all__"
        read_only_fields = ("created", "modified")
