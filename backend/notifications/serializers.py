from rest_framework import serializers
from .models import Notification, DeviceToken


class NotificationSerializer(serializers.ModelSerializer):
    class Meta:
        model = Notification
        fields = ['id', 'title', 'body', 'type', 'data', 'is_read', 'created_at']


class DeviceTokenSerializer(serializers.ModelSerializer):
    class Meta:
        model = DeviceToken
        fields = ['id', 'device_id', 'token', 'platform', 'created_at']
        read_only_fields = ['id', 'created_at']


class DeviceTokenRegisterSerializer(serializers.Serializer):
    device_id = serializers.CharField(max_length=64)
    token = serializers.CharField(max_length=512, trim_whitespace=True)
    previous_token = serializers.CharField(max_length=512, required=False, allow_blank=True)
    platform = serializers.ChoiceField(choices=['android', 'ios'])

    def validate_token(self, value):
        if not value.strip():
            raise serializers.ValidationError('A non-empty FCM token is required.')
        return value.strip()
