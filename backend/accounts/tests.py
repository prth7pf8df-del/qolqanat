from django.urls import reverse
from rest_framework.test import APITestCase
from django.contrib.auth import get_user_model
from unittest.mock import patch
from .models import CustomerProfile

User = get_user_model()


class AuthTests(APITestCase):
    def test_register_and_login(self):
        res = self.client.post('/api/auth/register/', {
            'email': 'test@example.com',
            'username': 'testuser',
            'first_name': 'Test',
            'last_name': 'User',
            'phone': '+77000000000',
            'password': 'StrongPass123',
            'password_confirm': 'StrongPass123',
            'role': 'customer'
        }, format='json')
        self.assertEqual(res.status_code, 201)
        self.assertIn('access', res.data)
        self.assertEqual(res.data['user']['email'], 'test@example.com')

        login = self.client.post('/api/auth/login/', {
            'email': 'test@example.com',
            'password': 'StrongPass123'
        }, format='json')
        self.assertEqual(login.status_code, 200)
        self.assertIn('access', login.data)

    def test_me_requires_auth(self):
        res = self.client.get('/api/auth/me/')
        self.assertEqual(res.status_code, 401)


class GoogleAuthTests(APITestCase):
    def claims(self, **updates):
        claims = {
            'sub': 'google-subject-123',
            'email': 'google-person@example.com',
            'email_verified': True,
            'iss': 'https://accounts.google.com',
            'name': 'Google Person',
            'given_name': 'Google',
            'family_name': 'Person',
            'aud': 'configured-web-client-id',
        }
        claims.update(updates)
        return claims

    @patch('accounts.views.verify_google_id_token')
    def test_new_google_identity_creates_customer_and_django_jwt(self, verify):
        verify.return_value = self.claims()
        response = self.client.post(
            '/api/auth/google/', {'id_token': 'signed-id-token'}, format='json'
        )
        self.assertEqual(response.status_code, 200, response.data)
        user = User.objects.get(email='google-person@example.com')
        self.assertEqual(user.google_sub, 'google-subject-123')
        self.assertTrue(user.has_usable_password() is False)
        self.assertTrue(user.is_customer)
        self.assertTrue(CustomerProfile.objects.filter(user=user).exists())
        self.assertIn('access', response.data)
        self.assertIn('refresh', response.data)

    @patch('accounts.views.verify_google_id_token')
    def test_existing_google_subject_reuses_same_account(self, verify):
        verify.return_value = self.claims()
        first = self.client.post('/api/auth/google/', {'id_token': 'id'}, format='json')
        second = self.client.post('/api/auth/google/', {'id_token': 'id'}, format='json')
        self.assertEqual(first.status_code, 200)
        self.assertEqual(second.status_code, 200)
        self.assertEqual(User.objects.filter(google_sub='google-subject-123').count(), 1)

    @patch('accounts.views.verify_google_id_token')
    def test_password_account_email_conflict_requires_safe_linking(self, verify):
        User.objects.create_user(
            email='google-person@example.com', username='existing', password='SecurePass123!'
        )
        verify.return_value = self.claims()
        response = self.client.post(
            '/api/auth/google/', {'id_token': 'id'}, format='json'
        )
        self.assertEqual(response.status_code, 409)
        self.assertEqual(response.data['code'], 'account_link_required')
        self.assertEqual(User.objects.count(), 1)

    @patch('accounts.views.verify_google_id_token')
    def test_invalid_expired_or_wrong_audience_google_token_is_rejected(self, verify):
        for failure in ('bad signature', 'expired token', 'wrong audience'):
            with self.subTest(failure=failure):
                verify.side_effect = ValueError(failure)
                response = self.client.post(
                    '/api/auth/google/', {'id_token': 'invalid'}, format='json'
                )
                self.assertEqual(response.status_code, 401)
