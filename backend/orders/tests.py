from rest_framework.test import APITestCase
from django.contrib.auth import get_user_model
from accounts.models import ProviderProfile
from catalog.models import Category, Service, ProviderService
from orders.models import Order
from home.models import Property, Equipment

User = get_user_model()


class OrderFlowTests(APITestCase):
    def setUp(self):
        self.customer = User.objects.create_user(username='cust1', email='cust1@test.com', password='StrongPass123', is_customer=True)
        self.prov_user = User.objects.create_user(username='prov1', email='prov1@test.com', password='StrongPass123', is_provider=True, is_customer=True, active_role='provider')
        self.provider = ProviderProfile.objects.create(user=self.prov_user, display_name='Prov', city='Kyzylorda')
        self.cat = Category.objects.create(name='Электрика', slug='electric')
        self.service = Service.objects.create(category=self.cat, name='Розетка', slug='socket', base_price=2000)
        ProviderService.objects.create(provider=self.provider, service=self.service, price=2500)

    def auth(self, user):
        res = self.client.post('/api/auth/login/', {'email': user.email, 'password': 'StrongPass123'}, format='json')
        self.client.credentials(HTTP_AUTHORIZATION=f"Bearer {res.data['access']}")

    def test_customer_creates_and_provider_accepts(self):
        self.auth(self.customer)
        res = self.client.post('/api/orders/', {
            'provider': self.provider.id,
            'service': self.service.id,
            'provider_service': self.provider.services.get(service=self.service).id,
            'address_text': 'ул. Тест 1',
            'description': 'Нужно установить розетку',
            'price': '1.00'
        }, format='json')
        self.assertEqual(res.status_code, 201)
        order_id = res.data['id']
        self.assertEqual(res.data['status'], 'pending')
        self.assertEqual(float(res.data['price']), 2500.0)
        self.assertEqual(res.data['provider_service'], self.provider.services.get(service=self.service).id)

        # provider accepts
        self.auth(self.prov_user)
        res2 = self.client.post(f'/api/orders/{order_id}/status/', {'status': 'accepted'}, format='json')
        self.assertEqual(res2.status_code, 200)
        self.assertEqual(res2.data['status'], 'accepted')

        # cannot accept again (conflict / invalid transition)
        res3 = self.client.post(f'/api/orders/{order_id}/status/', {'status': 'accepted'}, format='json')
        self.assertEqual(res3.status_code, 409)

    def test_customer_cannot_accept(self):
        self.auth(self.customer)
        res = self.client.post('/api/orders/', {
            'provider': self.provider.id,
            'service': self.service.id,
            'address_text': 'ул. Тест 1',
            'description': 'test',
            'price': '2500.00'
        }, format='json')
        order_id = res.data['id']
        # customer tries to accept
        res2 = self.client.post(f'/api/orders/{order_id}/status/', {'status': 'accepted'}, format='json')
        self.assertEqual(res2.status_code, 403)

    def test_order_links_customer_property_and_equipment(self):
        prop = Property.objects.create(user=self.customer, name='Моя квартира', address='Кызылорда')
        equipment = Equipment.objects.create(property=prop, name='Стиральная машина')
        self.auth(self.customer)

        response = self.client.post('/api/orders/', {
            'provider': self.provider.id,
            'service': self.service.id,
            'address_text': 'Кызылорда',
            'description': 'Проверка техники',
            'price': '0',
            'property': prop.id,
            'equipment': equipment.id,
        }, format='json')

        self.assertEqual(response.status_code, 201)
        order = Order.objects.get(pk=response.data['id'])
        self.assertEqual(order.property_id, prop.id)
        self.assertEqual(order.equipment_id, equipment.id)

    def test_order_rejects_other_users_property(self):
        other = User.objects.create_user(username='other', email='other@test.com', password='StrongPass123')
        prop = Property.objects.create(user=other, name='Чужая квартира')
        equipment = Equipment.objects.create(property=prop, name='Холодильник')
        self.auth(self.customer)

        response = self.client.post('/api/orders/', {
            'provider': self.provider.id,
            'service': self.service.id,
            'address_text': 'Кызылорда',
            'description': 'Тест доступа',
            'price': '0',
            'property': prop.id,
            'equipment': equipment.id,
        }, format='json')

        self.assertEqual(response.status_code, 400)
        self.assertFalse(Order.objects.exists())

    def test_order_rejects_other_users_address(self):
        from catalog.models import Address
        other = User.objects.create_user(username='other_addr', email='other_addr@test.com', password='StrongPass123')
        foreign = Address.objects.create(user=other, street='Чужая улица 5')
        self.auth(self.customer)

        response = self.client.post('/api/orders/', {
            'provider': self.provider.id,
            'service': self.service.id,
            'address': foreign.id,
            'description': 'Тест доступа к адресу',
        }, format='json')

        self.assertEqual(response.status_code, 400)
        self.assertIn('address', response.data)
        self.assertFalse(Order.objects.exists())

    def test_order_accepts_own_address(self):
        from catalog.models import Address
        mine = Address.objects.create(user=self.customer, street='Моя улица 1')
        self.auth(self.customer)

        response = self.client.post('/api/orders/', {
            'provider': self.provider.id,
            'service': self.service.id,
            'address': mine.id,
            'description': 'Свой адрес',
        }, format='json')

        self.assertEqual(response.status_code, 201)
        self.assertEqual(response.data['address'], mine.id)
