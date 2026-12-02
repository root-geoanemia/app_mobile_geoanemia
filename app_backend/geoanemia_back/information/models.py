from django.db import models

from geoanemia_back.util.basemodel import BaseModel


class Information(BaseModel):
    title = models.CharField(
        max_length=255,
        verbose_name="Title",
        blank=True,
        null=True,
        default=None,
    )
    description = models.TextField(blank=True, null=True, default=None)
    content = models.TextField(blank=True, null=True, default=None)
    file = models.FileField(
        upload_to="information",
        blank=True,
        null=True,
        default=None,
    )
    url = models.URLField(blank=True, null=True, default=None)

    class Meta:
        verbose_name = "Information"
        verbose_name_plural = "Informations"

    def __str__(self):
        return self.title


class Event(BaseModel):
    title = models.CharField(
        max_length=255,
        verbose_name="Title",
        blank=True,
        null=True,
        default=None,
    )
    description = models.TextField(blank=True, null=True, default=None)
    file = models.FileField(upload_to="events", blank=True, null=True, default=None)
    start_datetime = models.DateTimeField(
        verbose_name="Start Date and Time",
        blank=True,
        null=True,
        default=None,
    )
    end_datetime = models.DateTimeField(
        verbose_name="End Date and Time",
        blank=True,
        null=True,
        default=None,
    )
    location = models.CharField(
        max_length=255,
        verbose_name="Location",
        blank=True,
        null=True,
        default=None,
    )

    class Meta:
        verbose_name = "Event"
        verbose_name_plural = "Events"

    def __str__(self):
        return self.title
