from urllib.parse import parse_qs
from channels.db import database_sync_to_async
from django.contrib.auth import get_user_model
from django.contrib.auth.models import AnonymousUser
from rest_framework_simplejwt.tokens import AccessToken, TokenError

User = get_user_model()

@database_sync_to_async
def get_user_from_token(token_string):
    """
    Decodifica el JWT, verifica que sea válido y retorna el usuario de la BD.
    """
    try:
        # Validamos el token usando la librería de SimpleJWT
        access_token = AccessToken(token_string)
        user_id = access_token['user_id']
        return User.objects.get(id=user_id, is_active=True)
    except (TokenError, User.DoesNotExist, Exception):
        # Si el token expiró, está mal formado o el usuario no existe, retorna Anónimo
        return AnonymousUser()

class TokenAuthMiddleware:
    """
    Middleware robusto que extrae el JWT del query string (?token=...) 
    y autentica la conexión WebSocket para Django Channels.
    """
    def __init__(self, inner):
        self.inner = inner

    async def __call__(self, scope, receive, send):
        # 1. Extraemos la parte de la URL después del "?"
        query_string = scope.get('query_string', b'').decode()
        query_dict = parse_qs(query_string)
        
        # 2. Buscamos el parámetro 'token'
        token = query_dict.get('token', [None])[0]
        
        # 3. Validamos e inyectamos el usuario en el 'scope'
        if token:
            scope['user'] = await get_user_from_token(token)
        else:
            scope['user'] = AnonymousUser()
            
        return await self.inner(scope, receive, send)