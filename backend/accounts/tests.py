from django.contrib.auth import get_user_model
from django.contrib.auth.hashers import check_password
from rest_framework.test import APITestCase
from django.core.files.uploadedfile import SimpleUploadedFile
from django.test import override_settings
import io
import tempfile
from PIL import Image
from unittest.mock import patch

from .models import CustomerProfile, ProviderProfile, ProviderPortfolioItem

User = get_user_model()


class AuthTests(APITestCase):
    def payload(self, **overrides):
        data = {
            'email': 'test@example.com',
            'first_name': 'Test',
            'last_name': 'User',
            'phone': '+77000000000',
            'password': 'StrongPass123!',
            'password_confirm': 'StrongPass123!',
        }
        data.update(overrides)
        return data

    def register(self, **overrides):
        return self.client.post('/api/auth/register/', self.payload(**overrides), format='json')

    def test_register_creates_hashed_user_customer_profile_and_tokens(self):
        response = self.register()

        self.assertEqual(response.status_code, 201, response.data)
        self.assertIn('access', response.data)
        self.assertIn('refresh', response.data)
        user = User.objects.get(email='test@example.com')
        self.assertTrue(check_password('StrongPass123!', user.password))
        self.assertTrue(user.is_customer)
        self.assertFalse(user.is_provider)
        profile = CustomerProfile.objects.get(user=user)
        self.assertEqual(profile.city, 'Кызылорда')
        self.assertEqual(response.data['user']['first_name'], 'Test')
        self.assertEqual(response.data['user']['last_name'], 'User')
        self.assertEqual(response.data['user']['phone'], '+77000000000')
        self.assertEqual(response.data['user']['customer_profile']['city'], 'Кызылорда')
        self.assertNotIn('password', response.data['user'])

        me = self.client.get(
            '/api/auth/me/',
            HTTP_AUTHORIZATION=f"Bearer {response.data['access']}",
        )
        self.assertEqual(me.status_code, 200)
        self.assertEqual(me.data['id'], user.id)
        self.assertEqual(me.data['customer_profile']['city'], profile.city)

    def test_register_with_provider_role_keeps_one_account_and_both_modes(self):
        response = self.register(role='provider')

        self.assertEqual(response.status_code, 201, response.data)
        user = User.objects.get(email='test@example.com')
        self.assertTrue(user.is_customer)
        self.assertTrue(user.is_provider)
        self.assertEqual(user.active_role, 'provider')
        self.assertTrue(CustomerProfile.objects.filter(user=user).exists())
        self.assertEqual(ProviderProfile.objects.get(user=user).display_name, 'Test User')

    def test_registration_normalizes_kazakhstan_phone(self):
        response = self.register(phone='8 (700) 000-00-00')
        self.assertEqual(response.status_code, 201, response.data)
        self.assertEqual(User.objects.get(email='test@example.com').phone, '+77000000000')

    def test_duplicate_email_and_phone_are_rejected(self):
        first = self.register()
        self.assertEqual(first.status_code, 201, first.data)

        duplicate_email = self.register(phone='+77000000001', email='TEST@example.com')
        self.assertEqual(duplicate_email.status_code, 400)
        self.assertIn('email', duplicate_email.data)

        duplicate_phone = self.register(email='other@example.com', phone='8 700 000 00 00')
        self.assertEqual(duplicate_phone.status_code, 400)
        self.assertIn('phone', duplicate_phone.data)

    def test_invalid_phone_and_password_confirmation_are_rejected(self):
        bad_phone = self.register(phone='123')
        self.assertEqual(bad_phone.status_code, 400)
        self.assertIn('phone', bad_phone.data)

        bad_confirmation = self.register(password_confirm='DifferentPass123!')
        self.assertEqual(bad_confirmation.status_code, 400)
        self.assertIn('password_confirm', bad_confirmation.data)
        self.assertFalse(User.objects.filter(email='test@example.com').exists())

    def test_email_login_succeeds_and_invalid_credentials_are_generic(self):
        registered = self.register()
        self.assertEqual(registered.status_code, 201, registered.data)

        login = self.client.post('/api/auth/login/', {
            'email': 'test@example.com',
            'password': 'StrongPass123!',
        }, format='json')
        self.assertEqual(login.status_code, 200, login.data)
        self.assertIn('access', login.data)
        self.assertIn('refresh', login.data)

        wrong_password = self.client.post('/api/auth/login/', {
            'email': 'test@example.com',
            'password': 'WrongPass123!',
        }, format='json')
        missing_account = self.client.post('/api/auth/login/', {
            'email': 'missing@example.com',
            'password': 'WrongPass123!',
        }, format='json')
        self.assertEqual(wrong_password.status_code, 401)
        self.assertEqual(missing_account.status_code, 401)
        self.assertEqual(wrong_password.data, missing_account.data)

    def test_switch_role_is_server_validated_and_uses_same_account(self):
        registered = self.register()
        self.assertEqual(registered.status_code, 201, registered.data)
        access = registered.data['access']

        switched = self.client.post(
            '/api/auth/switch-role/',
            {'role': 'provider'},
            format='json',
            HTTP_AUTHORIZATION=f'Bearer {access}',
        )
        self.assertEqual(switched.status_code, 200, switched.data)
        user = User.objects.get(email='test@example.com')
        self.assertEqual(switched.data['id'], user.id)
        self.assertTrue(user.is_provider)
        self.assertTrue(ProviderProfile.objects.filter(user=user).exists())

        invalid = self.client.post(
            '/api/auth/switch-role/',
            {'role': 'admin'},
            format='json',
            HTTP_AUTHORIZATION=f'Bearer {access}',
        )
        self.assertEqual(invalid.status_code, 400)

    def test_me_requires_authentication(self):
        response = self.client.get('/api/auth/me/')
        self.assertEqual(response.status_code, 401)

    def test_logout_blacklists_refresh_token(self):
        registered = self.register()
        response = self.client.post(
            '/api/auth/logout/',
            {'refresh': registered.data['refresh']},
            format='json',
            HTTP_AUTHORIZATION=f"Bearer {registered.data['access']}",
        )
        self.assertEqual(response.status_code, 204)
        refreshed = self.client.post(
            '/api/auth/refresh/',
            {'refresh': registered.data['refresh']},
            format='json',
        )
        self.assertEqual(refreshed.status_code, 401)

    def test_duplicate_username_is_a_validation_error(self):
        first = self.register()
        self.assertEqual(first.status_code, 201, first.data)
        duplicate = self.register(
            email='other@example.com', username='test', phone='+77000000001'
        )
        self.assertEqual(duplicate.status_code, 400)
        self.assertIn('username', duplicate.data)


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


class ProviderPortfolioTests(APITestCase):
    def setUp(self):
        self.media_dir = tempfile.TemporaryDirectory()
        self.addCleanup(self.media_dir.cleanup)
        self.override = override_settings(MEDIA_ROOT=self.media_dir.name)
        self.override.enable()
        self.addCleanup(self.override.disable)
        self.provider_user = User.objects.create_user(
            email='portfolio-provider@example.com', username='portfolio-provider',
            password='StrongPass123!', is_provider=True,
        )
        self.provider = ProviderProfile.objects.create(user=self.provider_user, display_name='Мастер')
        self.other_provider_user = User.objects.create_user(
            email='portfolio-other@example.com', username='portfolio-other',
            password='StrongPass123!', is_provider=True,
        )
        ProviderProfile.objects.create(user=self.other_provider_user, display_name='Другой мастер')
        self.customer = User.objects.create_user(
            email='portfolio-customer@example.com', username='portfolio-customer',
            password='StrongPass123!',
        )

    def authenticate(self, user):
        response = self.client.post('/api/auth/login/', {
            'email': user.email, 'password': 'StrongPass123!',
        }, format='json')
        self.client.credentials(HTTP_AUTHORIZATION=f"Bearer {response.data['access']}")

    @staticmethod
    def image_upload():
        stream = io.BytesIO()
        Image.new('RGB', (2, 2), color='white').save(stream, format='PNG')
        content = stream.getvalue()
        return SimpleUploadedFile('work.png', content, content_type='image/png')

    def test_provider_owns_portfolio_and_public_profile_exposes_real_items(self):
        self.authenticate(self.provider_user)
        created = self.client.post(
            '/api/auth/provider-profile/me/portfolio/',
            {'image': self.image_upload(), 'caption': 'Установка розетки'},
            format='multipart',
        )

        self.assertEqual(created.status_code, 201, created.data)
        public = self.client.get(f'/api/auth/providers/{self.provider.id}/')
        self.assertEqual(len(public.data['portfolio']), 1)
        self.assertEqual(public.data['portfolio'][0]['caption'], 'Установка розетки')

        self.authenticate(self.other_provider_user)
        denied = self.client.delete(f"/api/auth/provider-profile/me/portfolio/{created.data['id']}/")
        self.assertEqual(denied.status_code, 404)
        self.assertTrue(ProviderPortfolioItem.objects.filter(pk=created.data['id']).exists())

    def test_customer_cannot_upload_portfolio_or_become_provider(self):
        self.authenticate(self.customer)
        response = self.client.post(
            '/api/auth/provider-profile/me/portfolio/',
            {'image': self.image_upload()},
            format='multipart',
        )

        self.assertEqual(response.status_code, 403)
        self.customer.refresh_from_db()
        self.assertFalse(self.customer.is_provider)
        self.assertFalse(ProviderPortfolioItem.objects.exists())


class PublicProviderPrivacyTests(APITestCase):
    def test_public_provider_profile_hides_email(self):
        user = User.objects.create_user(
            username='privacy_pro', email='privacy_pro@test.com',
            password='StrongPass123', is_provider=True,
        )
        profile = ProviderProfile.objects.create(user=user, display_name='Privacy Pro')
        res = self.client.get(f'/api/auth/providers/{profile.id}/')
        self.assertEqual(res.status_code, 200)
        self.assertNotIn('email', res.data)
        self.assertNotIn('privacy_pro@test.com', str(res.content))

    def test_public_provider_detail_requires_provider_account(self):
        user = User.objects.create_user(
            username='former_pro', email='former_pro@test.com',
            password='StrongPass123', is_provider=False,
        )
        profile = ProviderProfile.objects.create(user=user, display_name='Former')
        res = self.client.get(f'/api/auth/providers/{profile.id}/')
        self.assertEqual(res.status_code, 404)

    def test_pagination_links_use_https_behind_proxy(self):
        res = self.client.get('/api/categories/', HTTP_X_FORWARDED_PROTO='https')
        self.assertEqual(res.status_code, 200)
        next_link = res.data.get('next')
        if next_link:
            self.assertTrue(next_link.startswith('https://'))


class DeleteAccountTests(APITestCase):
    def make_user(self, email='del@example.com', **extra):
        user = User.objects.create_user(email=email, username=email, password='StrongPass123!', **extra)
        CustomerProfile.objects.create(user=user)
        return user

    def test_requires_authentication(self):
        response = self.client.delete('/api/auth/me/')
        self.assertEqual(response.status_code, 401)

    def test_customer_account_is_deleted_and_email_freed(self):
        user = self.make_user()
        self.client.force_authenticate(user)
        response = self.client.delete('/api/auth/me/', {}, format='json')
        self.assertEqual(response.status_code, 204)
        self.assertFalse(User.objects.filter(pk=user.pk).exists())
        self.assertFalse(CustomerProfile.objects.filter(user_id=user.pk).exists())

    def test_refresh_token_is_blacklisted(self):
        from rest_framework_simplejwt.tokens import RefreshToken
        user = self.make_user()
        refresh = str(RefreshToken.for_user(user))
        self.client.force_authenticate(user)
        self.client.delete('/api/auth/me/', {'refresh': refresh}, format='json')
        self.client.force_authenticate(None)
        response = self.client.post('/api/auth/refresh/', {'refresh': refresh}, format='json')
        self.assertEqual(response.status_code, 401)

    def test_provider_with_orders_is_anonymised_not_deleted(self):
        from catalog.models import Category, Service
        from orders.models import Order
        provider_user = self.make_user('pro@example.com', is_provider=True, phone='+77001112233')
        profile = ProviderProfile.objects.create(user=provider_user, display_name='Pro', address='ул. 1')
        customer = self.make_user('cust@example.com')
        category = Category.objects.create(name='C', slug='c-del')
        service = Service.objects.create(category=category, name='S', slug='s-del')
        order = Order.objects.create(customer=customer, provider=profile, service=service)

        self.client.force_authenticate(provider_user)
        response = self.client.delete('/api/auth/me/', {}, format='json')

        self.assertEqual(response.status_code, 204)
        provider_user.refresh_from_db()
        profile.refresh_from_db()
        self.assertFalse(provider_user.is_active)
        self.assertFalse(provider_user.is_provider)
        self.assertEqual(provider_user.phone, '')
        self.assertTrue(provider_user.email.endswith('@deleted.invalid'))
        self.assertFalse(provider_user.has_usable_password())
        self.assertFalse(profile.is_available)
        self.assertEqual(profile.address, '')
        self.assertTrue(Order.objects.filter(pk=order.pk).exists())
        self.assertEqual(
            self.client.post('/api/auth/login/', {'email': 'pro@example.com', 'password': 'StrongPass123!'}, format='json').status_code,
            401,
        )

    def test_staff_cannot_delete_from_app(self):
        user = self.make_user('staff@example.com', is_staff=True)
        self.client.force_authenticate(user)
        response = self.client.delete('/api/auth/me/', {}, format='json')
        self.assertEqual(response.status_code, 403)
        self.assertTrue(User.objects.filter(pk=user.pk).exists())
