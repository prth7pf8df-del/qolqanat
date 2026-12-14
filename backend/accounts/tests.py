from django.urls import reverse
from rest_framework.test import APITestCase
from django.contrib.auth import get_user_model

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
