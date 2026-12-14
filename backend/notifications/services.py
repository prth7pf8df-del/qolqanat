import json
from .models import Notification, DeviceToken


def create_notification(user, title, body='', type='', data=None):
    notif = Notification.objects.create(
        user=user,
        title=title,
        body=body,
        type=type,
        data=data or {},
    )
    # Best-effort FCM push
    try:
        send_fcm_push(user, title, body, data or {})
    except Exception:
        pass
    return notif


def send_fcm_push(user, title, body, data):
    """Send push via FCM if configured. Safe no-op if not configured."""
    from django.conf import settings
    creds_json = settings.FIREBASE_CREDENTIALS_JSON
    if not creds_json:
        return
    try:
        import firebase_admin
        from firebase_admin import credentials, messaging
        if not firebase_admin._apps:
            cred_dict = json.loads(creds_json)
            cred = credentials.Certificate(cred_dict)
            firebase_admin.initialize_app(cred)
        tokens = list(DeviceToken.objects.filter(user=user).values_list('token', flat=True))
        if not tokens:
            return
        message = messaging.MulticastMessage(
            notification=messaging.Notification(title=title, body=body),
            data={k: str(v) for k, v in (data or {}).items()},
            tokens=tokens,
        )
        messaging.send_each_for_multicast(message)
    except Exception:
        # Don't break main flow if push fails
        return
