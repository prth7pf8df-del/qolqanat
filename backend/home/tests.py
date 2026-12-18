from rest_framework.test import APITestCase
from django.contrib.auth import get_user_model
from .models import Property, Equipment, MaintenanceReminder

User = get_user_model()


class HomeTests(APITestCase):
    def setUp(self):
        self.user = User.objects.create_user(username='home1', email='home1@test.com', password='StrongPass123')
        res = self.client.post('/api/auth/login/', {'email': 'home1@test.com', 'password': 'StrongPass123'}, format='json')
        self.client.credentials(HTTP_AUTHORIZATION=f"Bearer {res.data['access']}")

    def test_create_property_and_reminder(self):
        p = self.client.post('/api/home/properties/', {'name': 'Моя квартира', 'address': 'Кызылорда', 'property_type': 'apartment'}, format='json')
        self.assertEqual(p.status_code, 201)
        prop_id = p.data['id']
        r = self.client.post('/api/home/reminders/', {'property': prop_id, 'title': 'Чистка кондиционера', 'due_date': '2026-12-20'}, format='json')
        self.assertEqual(r.status_code, 201)
        self.assertEqual(Property.objects.filter(user=self.user).count(), 1)
        self.assertEqual(MaintenanceReminder.objects.filter(property_id=prop_id).count(), 1)

    def test_check_due_reminders(self):
        p = self.client.post('/api/home/properties/', {'name': 'Дом', 'address': 'Адрес', 'property_type': 'house'}, format='json')
        prop_id = p.data['id']
        # past due
        self.client.post('/api/home/reminders/', {'property': prop_id, 'title': 'Проверка фильтра', 'due_date': '2020-01-01'}, format='json')
        res = self.client.post('/api/home/reminders/check-due/', {}, format='json')
        self.assertEqual(res.status_code, 200)
        self.assertEqual(res.data['notified'], 1)

    def test_property_list_is_authenticated_and_user_scoped(self):
        own = Property.objects.create(user=self.user, name='Моя квартира')
        other = User.objects.create_user(username='home2', email='home2@test.com', password='StrongPass123')
        Property.objects.create(user=other, name='Чужой дом')

        response = self.client.get('/api/home/properties/')

        self.assertEqual(response.status_code, 200)
        results = response.data.get('results', response.data)
        self.assertEqual([item['id'] for item in results], [own.id])

    def test_property_endpoint_requires_authentication(self):
        self.client.credentials()
        response = self.client.get('/api/home/properties/')
        self.assertEqual(response.status_code, 401)

    def test_equipment_can_only_be_created_for_owned_property(self):
        property_response = self.client.post(
            '/api/home/properties/',
            {'name': 'Моя квартира', 'property_type': 'apartment'},
            format='json',
        )
        self.assertEqual(property_response.status_code, 201)
        property_id = property_response.data['id']

        equipment_response = self.client.post(
            '/api/home/equipment/',
            {'property': property_id, 'name': 'Стиральная машина'},
            format='json',
        )
        self.assertEqual(equipment_response.status_code, 201)
        self.assertEqual(equipment_response.data['property'], property_id)

        other = User.objects.create_user(username='home3', email='home3@test.com', password='StrongPass123')
        foreign = Property.objects.create(user=other, name='Чужой дом')
        denied = self.client.post(
            '/api/home/equipment/',
            {'property': foreign.id, 'name': 'Чужая техника'},
            format='json',
        )
        self.assertEqual(denied.status_code, 403)
