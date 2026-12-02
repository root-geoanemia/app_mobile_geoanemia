from django.contrib import admin

from geoanemia_back.information.models import Event
from geoanemia_back.information.models import Information


@admin.register(Information)
class InformationAdmin(admin.ModelAdmin):
    fieldsets = (
        (None, {"fields": ("title", "description", "content", "url")}),
        ("Archivo", {"fields": ("file",)}),
        ("Tiempos", {"fields": ("created", "modified")}),
    )
    readonly_fields = ("created", "modified")
    list_display = ["title", "description", "url", "created", "modified"]
    search_fields = ["title", "description", "content", "url"]
    ordering = ["created"]
    list_filter = ["created", "modified"]


@admin.register(Event)
class EventAdmin(admin.ModelAdmin):
    fieldsets = (
        (None, {"fields": ("title", "description", "location")}),
        ("Archivo", {"fields": ("file",)}),
        ("Fechas y horas", {"fields": ("start_datetime", "end_datetime")}),
        ("Tiempos", {"fields": ("created", "modified")}),
    )
    readonly_fields = ("created", "modified")
    list_display = ["title", "start_datetime", "end_datetime", "location", "created"]
    search_fields = ["title", "description", "location"]
    ordering = ["-start_datetime"]
    list_filter = ["start_datetime", "created"]
