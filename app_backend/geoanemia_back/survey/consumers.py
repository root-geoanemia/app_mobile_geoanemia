import json
from channels.generic.websocket import AsyncWebsocketConsumer

class ImportProgressConsumer(AsyncWebsocketConsumer):
    async def connect(self):
        # AuthMiddlewareStack (que configuraremos en el paso 3) nos da el usuario actual
        user = self.scope["user"]
        
        if user.is_anonymous:
            # Si no está logueado, le cerramos la puerta en la cara
            await self.close()
        else:
            # Creamos un "cuarto" (group) exclusivo para este usuario. Ej: user_5_imports
            self.group_name = f"user_{user.id}_imports"
            
            # Nos unimos al cuarto en Redis
            await self.channel_layer.group_add(self.group_name, self.channel_name)
            await self.accept()

    async def disconnect(self, close_code):
        # Al cerrar la pestaña, salimos del cuarto para no consumir memoria
        if hasattr(self, 'group_name'):
            await self.channel_layer.group_discard(self.group_name, self.channel_name)

    # --- LA MAGIA: ESTE MÉTODO ES LLAMADO DESDE CELERY/WORKER ---
    async def import_status_update(self, event):
        """
        Recibe un evento desde Redis y se lo envía como JSON al Frontend.
        """
        message = event["message"]
        
        # Le enviamos los datos al navegador (Angular/React/Vue)
        await self.send(text_data=json.dumps(message))