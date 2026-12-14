
import json
from channels.generic.websocket import AsyncWebsocketConsumer
from channels.db import database_sync_to_async
from django.contrib.auth.models import AnonymousUser


class ChatConsumer(AsyncWebsocketConsumer):
    async def connect(self):
        self.conversation_id = self.scope['url_route']['kwargs']['conversation_id']
        self.group_name = f"chat_{self.conversation_id}"
        user = self.scope.get('user')
        if not user or isinstance(user, AnonymousUser) or not user.is_authenticated:
            await self.close()
            return
        allowed = await self.is_participant(user.id, self.conversation_id)
        if not allowed:
            await self.close()
            return
        await self.channel_layer.group_add(self.group_name, self.channel_name)
        await self.accept()

    async def disconnect(self, close_code):
        if hasattr(self, 'group_name'):
            await self.channel_layer.group_discard(self.group_name, self.channel_name)

    async def receive(self, text_data=None, bytes_data=None):
        if not text_data:
            return
        try:
            data = json.loads(text_data)
        except Exception:
            return
        text = (data.get('text') or '').strip()
        if not text:
            return
        user = self.scope['user']
        msg = await self.save_message(user.id, self.conversation_id, text)
        await self.channel_layer.group_send(
            self.group_name,
            {'type': 'chat.message', 'message': msg}
        )

    async def chat_message(self, event):
        await self.send(text_data=json.dumps(event['message']))

    @database_sync_to_async
    def is_participant(self, user_id, conversation_id):
        from .models import Conversation
        from accounts.models import ProviderProfile
        try:
            conv = Conversation.objects.select_related('provider').get(pk=conversation_id)
        except Conversation.DoesNotExist:
            return False
        if conv.customer_id == user_id:
            return True
        return ProviderProfile.objects.filter(user_id=user_id, id=conv.provider_id).exists()

    @database_sync_to_async
    def save_message(self, user_id, conversation_id, text):
        from django.contrib.auth import get_user_model
        from .models import Conversation, Message
        from .serializers import MessageSerializer
        from notifications.services import create_notification
        User = get_user_model()
        user = User.objects.get(id=user_id)
        conv = Conversation.objects.select_related('provider__user', 'customer').get(pk=conversation_id)
        msg = Message.objects.create(conversation=conv, sender=user, text=text)
        conv.save(update_fields=['updated_at'])
        target = conv.provider.user if user_id == conv.customer_id else conv.customer
        create_notification(target, 'Новое сообщение', text[:80], 'new_message', {'conversation_id': conv.id, 'order_id': conv.order_id})
        return {
            'id': msg.id,
            'conversation': conv.id,
            'sender': user.id,
            'sender_name': (f"{user.first_name} {user.last_name}".strip() or user.email),
            'text': msg.text,
            'is_read': msg.is_read,
            'created_at': msg.created_at.isoformat(),
        }
