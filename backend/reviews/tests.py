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

    def _image(self, name='photo.png'):
        import io
        from PIL import Image
        from django.core.files.uploadedfile import SimpleUploadedFile
        buf = io.BytesIO()
        Image.new('RGB', (8, 8), (40, 120, 80)).save(buf, format='PNG')
        return SimpleUploadedFile(name, buf.getvalue(), content_type='image/png')

    def test_review_with_before_and_after_photos(self):
        self.customer.first_name, self.customer.last_name = 'Айгерим', 'Сапарова'
        self.customer.save()
        self.auth(self.customer)
        res = self.client.post('/api/reviews/', {
            'order': self.order.id, 'rating': 5, 'text': 'Кран больше не течёт',
            'before_photos': [self._image('b1.png')],
            'after_photos': [self._image('a1.png'), self._image('a2.png')],
        }, format='multipart')
        self.assertEqual(res.status_code, 201, res.data)
        self.client.credentials()
        res = self.client.get(f'/api/reviews/?provider={self.provider.id}')
        review = (res.data['results'] if isinstance(res.data, dict) else res.data)[0]
        self.assertEqual(review['customer_name'], 'Айгерим С.')
        kinds = sorted(p['kind'] for p in review['photos'])
        self.assertEqual(kinds, ['after', 'after', 'before'])
        self.assertTrue(all(p['image'] for p in review['photos']))

    def test_review_rejects_non_image_photo(self):
        from django.core.files.uploadedfile import SimpleUploadedFile
        self.auth(self.customer)
        res = self.client.post('/api/reviews/', {
            'order': self.order.id, 'rating': 5,
            'after_photos': [SimpleUploadedFile('x.png', b'not an image', content_type='image/png')],
        }, format='multipart')
        self.assertEqual(res.status_code, 400)
        self.assertFalse(hasattr(Order.objects.get(id=self.order.id), 'review'))

    def test_review_limits_photos_per_kind(self):
        self.auth(self.customer)
        res = self.client.post('/api/reviews/', {
            'order': self.order.id, 'rating': 5,
            'before_photos': [self._image(f'b{i}.png') for i in range(5)],
        }, format='multipart')
        self.assertEqual(res.status_code, 400)
