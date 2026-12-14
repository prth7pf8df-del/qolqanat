
from rest_framework import generics, permissions, status
from rest_framework.response import Response
from rest_framework.views import APIView
from django.shortcuts import get_object_or_404
from django.db.models import Q

from .models import Conversation, Message
from .serializers import ConversationSerializer, MessageSerializer


class ConversationListView(generics.ListAPIView):
    serializer_class = ConversationSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        user = self.request.user
        provider_profile = getattr(user, 'provider_profile', None)
        q = Q(customer=user)
        if provider_profile:
            q |= Q(provider=provider_profile)
        return Conversation.objects.filter(q).select_related('customer', 'provider', 'provider__user', 'order').distinct()


class ConversationDetailView(generics.RetrieveAPIView):
    serializer_class = ConversationSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        user = self.request.user
        provider_profile = getattr(user, 'provider_profile', None)
        q = Q(customer=user)
        if provider_profile:
            q |= Q(provider=provider_profile)
        return Conversation.objects.filter(q).select_related('customer', 'provider', 'provider__user', 'order')


class MessageListCreateView(generics.ListCreateAPIView):
    serializer_class = MessageSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_conversation(self):
        user = self.request.user
        provider_profile = getattr(user, 'provider_profile', None)
        q = Q(customer=user)
        if provider_profile:
            q |= Q(provider=provider_profile)
        return get_object_or_404(Conversation.objects.filter(q), pk=self.kwargs['conversation_id'])

    def get_queryset(self):
        conv = self.get_conversation()
        # mark others' messages as read
        conv.messages.filter(is_read=False).exclude(sender=self.request.user).update(is_read=True)
        return conv.messages.select_related('sender').all()

    def perform_create(self, serializer):
        conv = self.get_conversation()
        msg = serializer.save(conversation=conv, sender=self.request.user)
        conv.save(update_fields=['updated_at'])
        # notify other participant
        from notifications.services import create_notification
        if self.request.user.id == conv.customer_id:
            target = conv.provider.user
        else:
            target = conv.customer
        create_notification(target, 'Новое сообщение', msg.text[:80], 'new_message', {'conversation_id': conv.id, 'order_id': conv.order_id})
        # push over websocket channel layer
        try:
            from asgiref.sync import async_to_sync
            from channels.layers import get_channel_layer
            channel_layer = get_channel_layer()
            async_to_sync(channel_layer.group_send)(
                f"chat_{conv.id}",
                {
                    'type': 'chat.message',
                    'message': MessageSerializer(msg, context={'request': self.request}).data,
                }
            )
        except Exception:
            pass
