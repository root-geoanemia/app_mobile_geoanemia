from django.urls import path
from .consumers import ImportProgressConsumer

websocket_urlpatterns = [
    # El frontend se conectará a wss://tudominio.com/ws/imports/
    path("ws/imports/", ImportProgressConsumer.as_asgi()),
]