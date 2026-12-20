from django.contrib.auth import get_user_model
from rest_framework.test import APITestCase

from accounts.models import ProviderProfile
from catalog.models import Category, ProviderService, Service
from orders.models import Order
from .models import Payment, SavedCard

User = get_user_model()


class SavedCardTests(APITestCase):
    def setUp(self):
        self.customer = User.objects.create_user(username='c', email='c@test.com', password='StrongPass123')
        self.other = User.objects.create_user(username='o', email='o@test.com', password='StrongPass123')
        prov_user = User.objects.create_user(username='p', email='p@test.com', password='StrongPass123', is_provider=True)
        self.provider = ProviderProfile.objects.create(user=prov_user, display_name='Pro')
        cat = Category.objects.create(name='Сантехника', slug='plumb')
        svc = Service.objects.create(category=cat, name='Кран', slug='tap', base_price=1000)
        ProviderService.objects.create(provider=self.provider, service=svc, price=1000)
        self.order = Order.objects.create(customer=self.customer, provider=self.provider, service=svc, address_text='a', price=5000)
        self.client.force_authenticate(self.customer)

    def add(self, **over):
        data = {'brand': 'visa', 'last4': '4242', 'exp_month': 12, 'exp_year': 2030}
        data.update(over)
        return self.client.post('/api/payments/cards/', data, format='json')

    def test_add_list_default_and_delete(self):
        first = self.add()
        self.assertEqual(first.status_code, 201, first.data)
        self.assertTrue(first.data['is_default'])
        self.assertTrue(first.data['is_test'])
        self.assertNotIn('token', first.data)
        second = self.add(brand='mastercard', last4='4444', exp_year=31)
        self.assertEqual(second.status_code, 201, second.data)
        self.assertFalse(second.data['is_default'])
        self.assertEqual(second.data['exp_year'], 2031)
        res = self.client.patch(f"/api/payments/cards/{second.data['id']}/", {'is_default': True}, format='json')
        self.assertEqual(res.status_code, 200)
        listed = self.client.get('/api/payments/cards/').data
        self.assertEqual([c['last4'] for c in listed], ['4444', '4242'])
        self.assertEqual(self.client.delete(f"/api/payments/cards/{second.data['id']}/").status_code, 204)
        self.assertTrue(SavedCard.objects.get(pk=first.data['id']).is_default)

    def test_bank_and_number_only_is_enough(self):
        r = self.client.post('/api/payments/cards/', {'bank': 'kaspi', 'brand': 'visa', 'last4': '4242'}, format='json')
        self.assertEqual(r.status_code, 201, r.content)
        self.assertEqual(r.json()['bank'], 'kaspi')
        self.assertIsNone(r.json()['exp_month'])
        bad = self.client.post('/api/payments/cards/', {'bank': 'nobank', 'last4': '1111'}, format='json')
        self.assertEqual(bad.status_code, 400)

    def test_full_number_and_cvv_are_refused(self):
        self.assertEqual(self.add(number='4242424242424242').status_code, 400)
        self.assertEqual(self.add(cvv='123').status_code, 400)
        self.assertEqual(self.add(last4='42424242').status_code, 400)
        self.assertFalse(SavedCard.objects.exists())

    def test_expired_card_is_refused(self):
        self.assertEqual(self.add(exp_month=1, exp_year=2020).status_code, 400)

    def test_cards_are_private(self):
        card = self.add().data
        self.client.force_authenticate(self.other)
        self.assertEqual(self.client.get('/api/payments/cards/').data, [])
        self.assertEqual(self.client.delete(f"/api/payments/cards/{card['id']}/").status_code, 404)
        res = self.client.post('/api/payments/create/', {'order': self.order.id, 'method': 'card_test', 'card': card['id']}, format='json')
        self.assertEqual(res.status_code, 404)

    def test_test_payment_with_saved_card(self):
        card = self.add().data
        res = self.client.post('/api/payments/create/', {'order': self.order.id, 'method': 'card_test', 'card': card['id']}, format='json')
        self.assertEqual(res.status_code, 201, res.data)
        self.assertEqual(res.data['card'], card['id'])
        self.assertTrue(res.data['is_test'])
        paid = self.client.post(f"/api/payments/{res.data['id']}/pay/").data
        self.assertEqual(paid['status'], Payment.STATUS_PAID)
        self.assertTrue(paid['is_test'])
        self.assertIn('Реальные средства не списывались', paid['note'])

    def test_deleting_account_removes_cards(self):
        self.add()
        self.customer.set_password('StrongPass123')
        self.customer.save()
        res = self.client.delete('/api/auth/me/', {'password': 'StrongPass123'}, format='json')
        self.assertEqual(res.status_code, 204)
        self.assertFalse(SavedCard.objects.filter(user=self.customer).exists())
