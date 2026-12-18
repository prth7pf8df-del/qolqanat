from django.db import models
from django.conf import settings


class DeviceToken(models.Model):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='device_tokens')
    device_id = models.CharField(max_length=64, blank=True, default='')
    token = models.CharField(max_length=512, unique=True)
    platform = models.CharField(max_length=20, blank=True, default='android')
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        constraints = [
            models.UniqueConstraint(
                fields=['user', 'device_id'],
                condition=~models.Q(device_id=''),
                name='unique_device_token_per_user_device',
            ),
        ]

    def __str__(self):
        return f"{self.user_id}:{self.platform}"


class Notification(models.Model):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='notifications')
    title = models.CharField(max_length=200)
    body = models.TextField(blank=True)
    type = models.CharField(max_length=50, blank=True)
    data = models.JSONField(default=dict, blank=True)
    is_read = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-created_at']

    def __str__(self):
        return f"Notif {self.user_id} {self.title}"
