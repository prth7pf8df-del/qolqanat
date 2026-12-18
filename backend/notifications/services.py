import json
import logging
from threading import Lock

from django.conf import settings
from django.db import transaction

from .models import Notification, DeviceToken

logger = logging.getLogger(__name__)
_firebase_app = None
_firebase_lock = Lock()


def create_notification(user, title, body='', type='', data=None):
    notif = Notification.objects.create(
        user=user,
        title=title,
        body=body,
        type=type,
        data=data or {},
    )
    try:
        send_fcm_push(user, title, body, data or {})
    except Exception as exc:  # Notifications must not break the business action.
        logger.warning('FCM delivery failed (%s).', exc.__class__.__name__)
    return notif


def _get_firebase_app():
    global _firebase_app
    credentials_json = getattr(settings, 'FIREBASE_CREDENTIALS_JSON', '')
    if not credentials_json:
        return None
    if _firebase_app is not None:
        return _firebase_app

    with _firebase_lock:
        if _firebase_app is not None:
            return _firebase_app
        import firebase_admin
        from firebase_admin import credentials

        credential_data = json.loads(credentials_json)
        configured_project = getattr(settings, 'FIREBASE_PROJECT_ID', '')
        credential_project = credential_data.get('project_id', '')
        if configured_project and credential_project != configured_project:
            raise ValueError('Firebase credential project does not match FIREBASE_PROJECT_ID.')
        try:
            _firebase_app = firebase_admin.get_app()
        except ValueError:
            _firebase_app = firebase_admin.initialize_app(
                credentials.Certificate(credential_data),
            )
        return _firebase_app


def send_fcm_push(user, title, body, data):
    """Send a push to this user's registered devices, pruning invalid tokens."""
    app = _get_firebase_app()
    if app is None:
        return 0

    try:
        from firebase_admin import messaging
    except ImportError:
        logger.error('Firebase Admin SDK is not installed.')
        return 0

    tokens = list(
        DeviceToken.objects.filter(user=user).values_list('token', flat=True)
    )
    sent = 0
    for start in range(0, len(tokens), 500):
        batch = tokens[start:start + 500]
        try:
            response = messaging.send_each_for_multicast(
                messaging.MulticastMessage(
                    notification=messaging.Notification(title=title, body=body),
                    data={key: _stringify(value) for key, value in (data or {}).items()},
                    tokens=batch,
                ),
                app=app,
            )
        except Exception as exc:
            logger.warning('FCM batch failed (%s).', type(exc).__name__)
            continue

        invalid = []
        for token, result in zip(batch, response.responses):
            if result.success:
                sent += 1
            elif isinstance(
                result.exception,
                (messaging.UnregisteredError, messaging.SenderIdMismatchError),
            ):
                invalid.append(token)
        if invalid:
            with transaction.atomic():
                DeviceToken.objects.filter(user=user, token__in=invalid).delete()
    return sent


def _stringify(value):
    if isinstance(value, str):
        return value
    if isinstance(value, (dict, list)):
        return json.dumps(value, separators=(',', ':'))
    if value is None:
        return ''
    return str(value)
