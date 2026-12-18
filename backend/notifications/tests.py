from types import SimpleNamespace
from unittest.mock import MagicMock, patch

from django.contrib.auth import get_user_model
from rest_framework.test import APITestCase

from .models import DeviceToken
from .services import send_fcm_push

User = get_user_model()


class DeviceTokenApiTests(APITestCase):
    def setUp(self):
        self.user = User.objects.create_user(
            email='device-owner@example.com',
            username='device-owner',
            password='ValidPass123!device',
        )
        self.other_user = User.objects.create_user(
            email='other-device-owner@example.com',
            username='other-device-owner',
            password='ValidPass123!device',
        )

    def register(self, user, **payload):
        self.client.force_authenticate(user=user)
        return self.client.post('/api/device-tokens/', payload, format='json')

    def test_registration_requires_authentication_and_valid_payload(self):
        response = self.client.post(
            '/api/device-tokens/',
            {'token': 'fcm-token', 'device_id': 'device-1', 'platform': 'android'},
            format='json',
        )
        self.assertEqual(response.status_code, 401)

        response = self.register(
            self.user,
            token='',
            device_id='device-1',
            platform='android',
        )
        self.assertEqual(response.status_code, 400)

    def test_token_refresh_updates_one_device_record(self):
        self.register(
            self.user,
            token='old-fcm-token',
            device_id='device-1',
            platform='android',
        )
        response = self.register(
            self.user,
            token='new-fcm-token',
            previous_token='old-fcm-token',
            device_id='device-1',
            platform='android',
        )
        self.assertEqual(response.status_code, 200, response.data)
        self.assertEqual(
            list(DeviceToken.objects.filter(user=self.user).values_list('token', flat=True)),
            ['new-fcm-token'],
        )

    def test_user_cannot_claim_or_delete_another_users_device_token(self):
        DeviceToken.objects.create(
            user=self.user,
            token='owner-token',
            device_id='device-1',
            platform='android',
        )

        conflict = self.register(
            self.other_user,
            token='owner-token',
            device_id='device-2',
            platform='android',
        )
        self.assertEqual(conflict.status_code, 409)
        self.assertEqual(DeviceToken.objects.get(token='owner-token').user, self.user)

        self.client.force_authenticate(user=self.other_user)
        deleted = self.client.delete(
            '/api/device-tokens/',
            {'token': 'owner-token', 'device_id': 'device-1'},
            format='json',
        )
        self.assertEqual(deleted.status_code, 200)
        self.assertEqual(deleted.data['deleted'], 0)
        self.assertTrue(DeviceToken.objects.filter(user=self.user, token='owner-token').exists())

    def test_delete_removes_only_current_users_device(self):
        DeviceToken.objects.create(
            user=self.user,
            token='owner-token',
            device_id='device-1',
            platform='android',
        )
        self.client.force_authenticate(user=self.user)
        response = self.client.delete(
            '/api/device-tokens/',
            {'device_id': 'device-1'},
            format='json',
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.data['deleted'], 1)
        self.assertFalse(DeviceToken.objects.filter(user=self.user).exists())


class FcmDeliveryTests(APITestCase):
    def setUp(self):
        self.user = User.objects.create_user(
            email='push-user@example.com',
            username='push-user',
            password='ValidPass123!push',
        )

    def test_unregistered_tokens_are_removed_after_multicast_send(self):
        class UnregisteredError(Exception):
            pass

        class SenderIdMismatchError(Exception):
            pass

        messaging = SimpleNamespace(
            UnregisteredError=UnregisteredError,
            SenderIdMismatchError=SenderIdMismatchError,
            Notification=lambda **kwargs: kwargs,
            MulticastMessage=lambda **kwargs: kwargs,
        )
        send = MagicMock(return_value=SimpleNamespace(
            responses=[
                SimpleNamespace(success=False, exception=UnregisteredError()),
                SimpleNamespace(success=True, exception=None),
            ],
        ))
        messaging.send_each_for_multicast = send
        fake_firebase_admin = SimpleNamespace(messaging=messaging)
        DeviceToken.objects.create(
            user=self.user, token='expired-token', device_id='device-1', platform='android'
        )
        DeviceToken.objects.create(
            user=self.user, token='working-token', device_id='device-2', platform='android'
        )

        with patch.dict('sys.modules', {'firebase_admin': fake_firebase_admin}), patch(
            'notifications.services._get_firebase_app', return_value=object()
        ):
            sent = send_fcm_push(self.user, 'Order update', 'Your order changed', {'order_id': 42})

        self.assertEqual(sent, 1)
        self.assertFalse(DeviceToken.objects.filter(token='expired-token').exists())
        self.assertTrue(DeviceToken.objects.filter(token='working-token').exists())
