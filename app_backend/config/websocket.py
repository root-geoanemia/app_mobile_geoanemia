from channels.routing import URLRouter
from channels.auth import AuthMiddlewareStack
from channels.security.websocket import AllowedHostsOriginValidator
from geoanemia_back.survey.routing import websocket_urlpatterns
from geoanemia_back.survey.middlewares import TokenAuthMiddleware

# Channels toma el control:
# 1. AuthMiddlewareStack: Verifica el token/sesión y mete el usuario en el scope.
# 2. URLRouter: Busca la ruta "/ws/imports/" y la manda al Consumer.
websocket_application = AllowedHostsOriginValidator(
    TokenAuthMiddleware(
        URLRouter(
            websocket_urlpatterns
        )
    )
)