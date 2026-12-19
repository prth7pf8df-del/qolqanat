from rest_framework.test import APITestCase
from django.contrib.auth import get_user_model
from accounts.models import ProviderProfile
from catalog.models import Category, Service, ProviderService
from orders.models import Order

User = get_user_model()


class ReviewTests(APITestCase):
    def setUp(self):
        self.customer = User.objects.create_user(username='cust2', email='cust2@test.com', password='StrongPass123', is_customer=True)
        self.prov_user = User.objects.create_user(username='prov2', email='prov2@test.com', password='StrongPass123', is_provider=True)
        self.provider = ProviderProfile.objects.create(user=self.prov_user, display_name='Prov2')
        cat = Category.objects.create(name='Сантехника', slug='plumb')
        svc = Service.objects.create(category=cat, name='Кран', slug='tap', base_price=1000)
        ProviderService.objects.create(provider=self.provider, service=svc, price=1000)
        self.order = Order.objects.create(customer=self.customer, provider=self.provider, service=svc, address_text='addr', price=1000, status=Order.STATUS_COMPLETED)

    def auth(self, user):
        res = self.client.post('/api/auth/login/', {'email': user.email, 'password': 'StrongPass123'}, format='json')
        self.client.credentials(HTTP_AUTHORIZATION=f"Bearer {res.data['access']}")

    def test_review_only_for_completed_order(self):
        # create pending order
        pending = Order.objects.create(customer=self.customer, provider=self.provider, service=self.order.service, address_text='addr', price=1000, status=Order.STATUS_PENDING)
        self.auth(self.customer)
        res = self.client.post('/api/reviews/', {'order': pending.id, 'rating': 5, 'text': 'ok'}, format='json')
        self.assertEqual(res.status_code, 400)

    def test_create_review_success(self):
        self.auth(self.customer)
        res = self.client.post('/api/reviews/', {'order': self.order.id, 'rating': 5, 'text': 'Отлично!'}, format='json')
        self.assertEqual(res.status_code, 201)
        self.provider.refresh_from_db()
        self.assertEqual(float(self.provider.rating_avg), 5.0)
        self.assertEqual(self.provider.reviews_count, 1)

    def test_public_review_never_shows_email(self):
        self.auth(self.customer)
        self.client.post('/api/reviews/', {'order': self.order.id, 'rating': 4, 'text': 'ok'}, format='json')
        self.client.credentials()
        res = self.client.get(f'/api/reviews/?provider={self.provider.id}')
        self.assertEqual(res.status_code, 200)
        self.assertNotIn('cust2@test.com', str(res.content))
