from rest_framework import generics, permissions, status
from rest_framework.response import Response
from rest_framework.views import APIView
from django.db import transaction
from .models import Notification, DeviceToken
from .serializers import NotificationSerializer, DeviceTokenSerializer, DeviceTokenRegisterSerializer


class NotificationListView(generics.ListAPIView):
    serializer_class = NotificationSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Notification.objects.filter(user=self.request.user)


class NotificationMarkReadView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, pk):
        Notification.objects.filter(user=request.user, pk=pk).update(is_read=True)
        return Response({'ok': True})

    def patch(self, request, pk):
        Notification.objects.filter(user=request.user, pk=pk).update(is_read=True)
        return Response({'ok': True})


class NotificationMarkAllReadView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        Notification.objects.filter(user=request.user, is_read=False).update(is_read=True)
        return Response({'ok': True})


class DeviceTokenRegisterView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        serializer = DeviceTokenRegisterSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        values = serializer.validated_data
        token = values['token']
        device_id = values['device_id']
        if DeviceToken.objects.filter(token=token).exclude(user=request.user).exists():
            return Response(
                {'detail': 'This device token is already registered to another account.'},
                status=status.HTTP_409_CONFLICT,
            )
        with transaction.atomic():
            device_tokens = DeviceToken.objects.filter(user=request.user, device_id=device_id)
            previous = values.get('previous_token', '')
            if previous and previous != token:
                device_tokens.filter(token=previous).delete()
            device_tokens.exclude(token=token).delete()
            obj, _ = DeviceToken.objects.update_or_create(
                token=token,
                defaults={
                    'user': request.user,
                    'device_id': device_id,
                    'platform': values['platform'],
                },
            )
        return Response(DeviceTokenSerializer(obj).data)

    def delete(self, request):
        device_id = request.data.get('device_id')
        token = request.data.get('token')
        if not device_id and not token:
            return Response(
                {'detail': 'device_id or token is required'},
                status=status.HTTP_400_BAD_REQUEST,
            )
        tokens = DeviceToken.objects.filter(user=request.user)
        if device_id:
            tokens = tokens.filter(device_id=device_id)
        if token:
            tokens = tokens.filter(token=token)
        deleted, _ = tokens.delete()
        return Response({'deleted': deleted})
