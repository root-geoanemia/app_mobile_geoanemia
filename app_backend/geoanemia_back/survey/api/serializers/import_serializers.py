import os
from rest_framework import serializers
from geoanemia_back.survey.models import FormImportTask

class FormImportTaskSerializer(serializers.ModelSerializer):
    # Campos calculados para facilitarle la vida al Frontend
    original_filename = serializers.SerializerMethodField()
    status_display = serializers.CharField(source='get_status_display', read_only=True)
    form_name = serializers.CharField(source='form.name', read_only=True)
    uploader_name = serializers.CharField(source='uploader.get_full_name', read_only=True)

    class Meta:
        model = FormImportTask
        fields = [
            'id', 
            'form', 'form_name', 
            'uploader_name', 
            'original_filename', 'original_file', 
            'error_file', 
            'status', 'status_display',
            'total_rows', 'successful_rows', 'failed_rows', 
            'error_message',
            'created', 'modified'
        ]

    def get_original_filename(self, obj):
        """Extrae solo el nombre del archivo (ej: data1.csv) ignorando la ruta (/media/...)"""
        if obj.original_file:
            return os.path.basename(obj.original_file.name)
        return None