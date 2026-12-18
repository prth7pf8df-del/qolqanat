from django.contrib.auth import get_user_model
from rest_framework.test import APITestCase

from accounts.models import ProviderProfile
from .models import Category, Service, ProviderService
from orders.models import Order


class ProviderSearchFilterTests(APITestCase):
    def setUp(self):
        self.category = Category.objects.create(name='Сантехника', slug='plumbing-test')
        self.service = Service.objects.create(
            category=self.category,
            name='Ремонт труб',
            slug='pipe-repair',
            base_price=5000,
        )
        user_model = get_user_model()
        self.provider_user = user_model.objects.create_user(
            username='filter-provider',
            email='filter-provider@example.com',
            password='SecurePass123!filter',
            is_provider=True,
        )
        self.provider = ProviderProfile.objects.create(
            user=self.provider_user,
            display_name='Тестовый сантехник',
            city='Кызылорда',
            experience_years=8,
            rating_avg=4.8,
            is_available=True,
            is_verified=True,
        )
        ProviderService.objects.create(
            provider=self.provider,
            service=self.service,
            price=6500,
        )

    def test_provider_search_filters_by_price_experience_rating_city_and_verified(self):
        response = self.client.get(
            '/api/providers/',
            {
                'min_price': 6000,
                'max_price': 7000,
                'min_experience': 5,
                'min_rating': 4.5,
                'city': 'Кызыл',
                'verified': 'true',
                'available': 'true',
                'search': 'сантехник',
            },
        )

        self.assertEqual(response.status_code, 200)
        results = response.data.get('results', response.data)
        self.assertEqual(len(results), 1)
        self.assertEqual(results[0]['id'], self.provider.id)

    def test_provider_price_filter_excludes_out_of_range_profiles(self):
        response = self.client.get('/api/providers/', {'min_price': 7000})

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.data.get('results', response.data), [])

    def test_provider_service_filter_returns_only_offering_providers(self):
        response = self.client.get('/api/providers/', {'service': self.service.id})

        self.assertEqual(response.status_code, 200)
        results = response.data.get('results', response.data)
        self.assertEqual([item['id'] for item in results], [self.provider.id])

    def test_provider_category_filter_includes_offers_in_subcategories(self):
        child = Category.objects.create(
            name='Розетки и выключатели', slug='socket-child', parent=self.category,
        )
        self.service.category = child
        self.service.save(update_fields=['category'])

        response = self.client.get('/api/providers/', {'category': self.category.slug})

        self.assertEqual(response.status_code, 200)
        results = response.data.get('results', response.data)
        self.assertEqual([item['id'] for item in results], [self.provider.id])

    def test_provider_availability_filter_matches_real_profile_status(self):
        self.provider.is_available = False
        self.provider.save(update_fields=['is_available'])

        available = self.client.get('/api/providers/', {'service': self.service.id, 'available': 'true'})
        unavailable = self.client.get('/api/providers/', {'service': self.service.id, 'available': 'false'})

        self.assertEqual(available.data.get('results', available.data), [])
        results = unavailable.data.get('results', unavailable.data)
        self.assertEqual([item['id'] for item in results], [self.provider.id])

    def test_service_filter_by_parent_category_includes_subcategory_services(self):
        child = Category.objects.create(
            name='Розетки и выключатели', slug='socket-child-service', parent=self.category,
        )
        self.service.category = child
        self.service.save(update_fields=['category'])

        response = self.client.get('/api/services/', {'category__slug': self.category.slug})

        self.assertEqual(response.status_code, 200)
        results = response.data.get('results', response.data)
        self.assertEqual([item['id'] for item in results], [self.service.id])

    def test_public_provider_profile_includes_real_service_offer(self):
        response = self.client.get(f'/api/auth/providers/{self.provider.id}/')

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.data['id'], self.provider.id)
        self.assertEqual(len(response.data['services']), 1)
        self.assertEqual(response.data['services'][0]['service'], self.service.id)

    def test_service_detail_api_returns_actual_catalog_description_and_price(self):
        self.service.description = 'Замена смесителя по согласованию с исполнителем.'
        self.service.save(update_fields=['description'])

        response = self.client.get(f'/api/services/{self.service.id}/')

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.data['name'], self.service.name)
        self.assertEqual(response.data['description'], self.service.description)
        self.assertEqual(float(response.data['base_price']), float(self.service.base_price))


class CategoryCatalogTests(APITestCase):
    def test_categories_and_seeded_services_are_api_visible(self):
        response = self.client.get('/api/categories/')

        self.assertEqual(response.status_code, 200)
        results = response.data.get('results', response.data)
        self.assertEqual(Category.objects.filter(parent__isnull=True).count(), 7)
        self.assertTrue(any(item['parent'] is None for item in results))
        self.assertTrue(any(item['parent'] is not None for item in results))
        service_response = self.client.get('/api/services/')
        service_results = service_response.data.get('results', service_response.data)
        self.assertGreaterEqual(len(service_results), 12)
        root = next(item for item in results if item['slug'] == 'cleaning')
        self.assertEqual(root['image_asset'], 'assets/images/services/categories/cleaning.jpg')
        self.assertEqual(root['icon_asset'], 'assets/images/icon/Cleaning.png')
        self.assertEqual(root['translations']['kk']['name'], 'Үй тазалау')
        self.assertFalse(any(item['slug'] == 'furniture-assembly-home' for item in results))
        self.assertEqual(
            Service.objects.get(slug='assemble-furniture').category.slug,
            'furniture-assembly',
        )
        self.assertEqual(Service.objects.get(slug='paint-room').category.slug, 'painting')

    def test_category_api_exposes_admin_configured_subcategories(self):
        parent = Category.objects.get(slug='plumbing')
        child = Category.objects.get(slug='leak-repair')
        self.assertEqual(child.parent_id, parent.id)
        response = self.client.get('/api/categories/')

        self.assertEqual(response.status_code, 200)
        results = response.data.get('results', response.data)
        child = next(item for item in results if item['slug'] == 'leak-repair')
        self.assertEqual(child['parent'], parent.id)

    def test_category_seed_is_safe_to_run_more_than_once(self):
        from importlib import import_module

        from django.db import connection
        migration = import_module('catalog.migrations.0002_seed_service_categories')
        apps = __import__('django.apps').apps.apps
        editor = type('Editor', (), {'connection': connection})()
        before = Category.objects.count()
        migration.seed_categories(apps, editor)
        migration.seed_categories(apps, editor)
        self.assertEqual(Category.objects.count(), before)

    def test_catalog_assets_and_localized_service_names_are_api_visible(self):
        response = self.client.get('/api/services/')
        self.assertEqual(response.status_code, 200)
        results = response.data.get('results', response.data)
        service = next(item for item in results if item['slug'] == 'diagnose-washing-machine')
        self.assertEqual(service['translations']['kk']['name'], 'Кір жуғыш машинаны тексеру')
        self.assertEqual(service['image_asset'], 'assets/images/services/categories/Washing machine check-up.jpeg')
        self.assertEqual(service['pricing_type'], 'on_request')

    def test_catalog_metadata_migration_is_idempotent_and_keeps_rows(self):
        from importlib import import_module
        from django.db import connection

        migration = import_module('catalog.migrations.0007_catalog_localization_and_assets')
        apps = __import__('django.apps').apps.apps
        editor = type('Editor', (), {'connection': connection})()
        counts = (Category.objects.count(), Service.objects.count())
        migration.apply_catalog_metadata(apps, editor)
        migration.apply_catalog_metadata(apps, editor)
        self.assertEqual((Category.objects.count(), Service.objects.count()), counts)
        self.assertEqual(Category.objects.filter(slug='cleaning').count(), 1)
        self.assertEqual(Service.objects.filter(slug='deep-cleaning').count(), 1)

    def test_service_catalog_seed_is_idempotent_and_uses_quote_pricing_without_providers(self):
        from importlib import import_module
        from django.db import connection

        migration = import_module('catalog.migrations.0005_seed_kyzylorda_services')
        apps = __import__('django.apps').apps.apps
        editor = type('Editor', (), {'connection': connection})()
        before = Service.objects.count()
        migration.seed_services(apps, editor)
        migration.seed_services(apps, editor)
        services = Service.objects.filter(is_active=True)
        self.assertEqual(Service.objects.count(), before)
        self.assertGreaterEqual(services.count(), 12)
        self.assertTrue(services.filter(pricing_type=Service.PRICE_ON_REQUEST).exists())
        self.assertFalse(ProviderService.objects.filter(service__in=services).exists())
        self.assertTrue(Category.objects.filter(parent__isnull=False).exists())

    def test_service_api_exposes_price_determination_type(self):
        category = Category.objects.create(name='Электрика', slug='price-type-test')
        service = Service.objects.create(
            category=category,
            name='Диагностика',
            slug='diagnostics',
            pricing_type=Service.PRICE_ON_REQUEST,
        )
        response = self.client.get(f'/api/services/{service.id}/')
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.data['pricing_type'], Service.PRICE_ON_REQUEST)


class ProviderServiceManagementTests(APITestCase):
    def setUp(self):
        User = get_user_model()
        self.provider_user = User.objects.create_user(
            username='offer-owner', email='offer-owner@example.com',
            password='SecurePass123!owner', is_provider=True,
        )
        self.provider = ProviderProfile.objects.create(
            user=self.provider_user, display_name='Мастер', is_available=True,
        )
        self.other_user = User.objects.create_user(
            username='other-offer-owner', email='other-owner@example.com',
            password='SecurePass123!other', is_provider=True,
        )
        self.other_provider = ProviderProfile.objects.create(
            user=self.other_user, display_name='Другой мастер',
        )
        self.customer = User.objects.create_user(
            username='offer-customer', email='offer-customer@example.com',
            password='SecurePass123!customer',
        )
        self.category = Category.objects.create(name='Электрика', slug='provider-offer-electrical')
        self.service = Service.objects.create(
            category=self.category, name='Монтаж розетки', slug='provider-offer-socket',
        )

    def authenticate(self, user):
        response = self.client.post('/api/auth/login/', {
            'email': user.email, 'password': 'SecurePass123!owner' if user == self.provider_user else (
                'SecurePass123!other' if user == self.other_user else 'SecurePass123!customer'
            ),
        }, format='json')
        self.client.credentials(HTTP_AUTHORIZATION=f"Bearer {response.data['access']}")

    def create_offer(self, **overrides):
        payload = {
            'service': self.service.id,
            'pricing_type': ProviderService.PRICE_FIXED,
            'price': '5000.00',
            'price_unit': 'за работу',
            'description': 'Монтаж с проверкой подключения.',
            'experience_years': 4,
            'is_active': True,
        }
        payload.update(overrides)
        return self.client.post('/api/my/provider-services/', payload, format='json')

    def test_provider_creates_offer_and_duplicate_is_rejected(self):
        self.authenticate(self.provider_user)

        response = self.create_offer()
        duplicate = self.create_offer()

        self.assertEqual(response.status_code, 201)
        self.assertEqual(response.data['pricing_type'], ProviderService.PRICE_FIXED)
        self.assertEqual(response.data['experience_years'], 4)
        self.assertTrue(response.data['created_at'])
        self.assertEqual(duplicate.status_code, 400)
        self.assertEqual(ProviderService.objects.filter(provider=self.provider, service=self.service).count(), 1)

    def test_customer_cannot_create_provider_offer_or_be_promoted_by_endpoint(self):
        self.authenticate(self.customer)
        response = self.create_offer()
        self.customer.refresh_from_db()

        self.assertEqual(response.status_code, 403)
        self.assertFalse(self.customer.is_provider)
        self.assertFalse(ProviderService.objects.exists())

    def test_owner_scope_prevents_read_update_and_delete_of_another_offer(self):
        offer = ProviderService.objects.create(provider=self.other_provider, service=self.service, price=3000)
        self.authenticate(self.provider_user)

        self.assertEqual(self.client.get(f'/api/my/provider-services/{offer.id}/').status_code, 404)
        self.assertEqual(self.client.patch(f'/api/my/provider-services/{offer.id}/', {'price': 1}, format='json').status_code, 404)
        self.assertEqual(self.client.delete(f'/api/my/provider-services/{offer.id}/').status_code, 404)
        offer.refresh_from_db()
        self.assertEqual(float(offer.price), 3000.0)

    def test_quote_offer_has_no_fake_price_and_is_hidden_from_public_when_inactive(self):
        self.authenticate(self.provider_user)
        response = self.create_offer(pricing_type=ProviderService.PRICE_ON_REQUEST, price='9000', experience_years=None)
        self.assertEqual(response.status_code, 201)
        self.assertEqual(float(response.data['price']), 0.0)

        offer_id = response.data['id']
        public = self.client.get(f'/api/auth/providers/{self.provider.id}/')
        self.assertEqual(len(public.data['services']), 1)
        self.assertEqual(public.data['services'][0]['pricing_type'], ProviderService.PRICE_ON_REQUEST)

        self.client.patch(f'/api/my/provider-services/{offer_id}/', {'is_active': False}, format='json')
        public = self.client.get(f'/api/auth/providers/{self.provider.id}/')
        self.assertEqual(public.data['services'], [])
        self.assertEqual(self.client.get('/api/providers/', {'service': self.service.id}).data.get('results', []), [])

    def test_offer_cannot_be_deleted_while_active_order_uses_it(self):
        offer = ProviderService.objects.create(provider=self.provider, service=self.service, price=5000)
        order = Order.objects.create(
            customer=self.customer, provider=self.provider, service=self.service,
            provider_service=offer, price=5000, address_text='Кызылорда',
        )
        self.authenticate(self.provider_user)

        blocked = self.client.delete(f'/api/my/provider-services/{offer.id}/')
        self.assertEqual(blocked.status_code, 409)
        self.assertTrue(ProviderService.objects.filter(pk=offer.id).exists())

        order.status = Order.STATUS_COMPLETED
        order.save(update_fields=['status'])
        deleted = self.client.delete(f'/api/my/provider-services/{offer.id}/')
        order.refresh_from_db()
        self.assertEqual(deleted.status_code, 204)
        self.assertIsNone(order.provider_service_id)
        self.assertEqual(float(order.price), 5000.0)

    def test_legacy_active_order_without_offer_link_also_blocks_offer_deletion(self):
        offer = ProviderService.objects.create(provider=self.provider, service=self.service, price=5000)
        Order.objects.create(
            customer=self.customer, provider=self.provider, service=self.service,
            provider_service=None, price=4500, status=Order.STATUS_ACCEPTED,
            address_text='Кызылорда',
        )
        self.authenticate(self.provider_user)

        response = self.client.delete(f'/api/my/provider-services/{offer.id}/')

        self.assertEqual(response.status_code, 409)
        self.assertTrue(ProviderService.objects.filter(pk=offer.id).exists())

    def test_existing_offer_price_classification_migration_preserves_amounts_on_repeat(self):
        fixed = ProviderService.objects.create(provider=self.provider, service=self.service, price=4500)
        quote_service = Service.objects.create(
            category=self.category, name='Диагностика', slug='diagnose-offer',
        )
        quote = ProviderService.objects.create(provider=self.provider, service=quote_service, price=0)
        from importlib import import_module
        from django.db import connection

        migration = import_module('catalog.migrations.0006_providerservice_created_at_and_more')
        apps = __import__('django.apps').apps.apps
        editor = type('Editor', (), {'connection': connection})()
        migration.mark_existing_offer_pricing(apps, editor)
        migration.mark_existing_offer_pricing(apps, editor)
        fixed.refresh_from_db()
        quote.refresh_from_db()

        self.assertEqual(fixed.pricing_type, ProviderService.PRICE_FIXED)
        self.assertEqual(float(fixed.price), 4500.0)
        self.assertEqual(quote.pricing_type, ProviderService.PRICE_ON_REQUEST)
        self.assertEqual(float(quote.price), 0.0)

    def test_order_snapshots_fixed_price_and_ignores_customer_price(self):
        offer = ProviderService.objects.create(provider=self.provider, service=self.service, price=5000)
        self.authenticate(self.customer)
        payload = {
            'provider': self.provider.id,
            'service': self.service.id,
            'provider_service': offer.id,
            'address_text': 'Кызылорда',
            'description': 'Монтаж розетки',
            'price': '1.00',
        }

        first = self.client.post('/api/orders/', payload, format='json')
        self.assertEqual(first.status_code, 201)
        self.assertEqual(float(first.data['price']), 5000.0)

        offer.price = 8000
        offer.save(update_fields=['price'])
        first_order = Order.objects.get(pk=first.data['id'])
        self.assertEqual(float(first_order.price), 5000.0)

        second = self.client.post('/api/orders/', payload, format='json')
        self.assertEqual(second.status_code, 201)
        self.assertEqual(float(second.data['price']), 8000.0)

    def test_order_rejects_unavailable_offer_and_provider(self):
        offer = ProviderService.objects.create(provider=self.provider, service=self.service, price=5000)
        self.authenticate(self.customer)
        payload = {
            'provider': self.provider.id, 'service': self.service.id,
            'provider_service': offer.id, 'address_text': 'Кызылорда',
            'description': 'Заказ',
        }
        offer.is_active = False
        offer.save(update_fields=['is_active'])
        self.assertEqual(self.client.post('/api/orders/', payload, format='json').status_code, 400)

        offer.is_active = True
        offer.save(update_fields=['is_active'])
        self.provider.is_available = False
        self.provider.save(update_fields=['is_available'])
        self.assertEqual(self.client.post('/api/orders/', payload, format='json').status_code, 400)
