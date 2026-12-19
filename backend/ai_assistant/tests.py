from unittest.mock import patch
from rest_framework.test import APITestCase
from django.contrib.auth import get_user_model
from catalog.models import Category, Service
from accounts.models import ProviderProfile
from .models import AssistantConversation, PriceEstimate

User = get_user_model()


class AiAssistantTests(APITestCase):
    def setUp(self):
        self.user = User.objects.create_user(username='u1', email='u1@test.com', password='StrongPass123')
        res = self.client.post('/api/auth/login/', {'email': 'u1@test.com', 'password': 'StrongPass123'}, format='json')
        self.client.credentials(HTTP_AUTHORIZATION=f"Bearer {res.data['access']}")
        self.cat = Category.objects.get(slug='plumbing')

    @patch('ai_assistant.views.assistant_reply')
    def test_quick_ask_creates_conversation_and_message(self, mock_reply):
        mock_reply.return_value = {
            'reply': 'Похоже на протечку.',
            'category_slug': 'plumbing',
            'category_name': 'Сантехника',
            'possible_causes': ['Износ прокладки'],
            'safe_actions': ['Перекройте воду'],
            'clarifying_questions': [],
            'required_skills': ['Сантехника'],
            'urgency': 'normal',
            'needs_specialist': True,
            'disclaimer': 'Предварительная оценка.'
        }
        res = self.client.post('/api/ai/assistant/quick-ask/', {'text': 'У меня течет кран', 'language': 'ru'}, format='json')
        self.assertEqual(res.status_code, 200)
        self.assertIn('conversation_id', res.data)
        self.assertEqual(res.data['analysis']['category_slug'], 'plumbing')
        self.assertTrue(AssistantConversation.objects.filter(user=self.user).exists())

    @patch('ai_assistant.views.assistant_reply')
    def test_quick_ask_does_not_link_to_unknown_catalog_categories(self, mock_reply):
        mock_reply.return_value = {
            'reply': 'Предварительная рекомендация.',
            'category_slug': 'category-that-is-not-in-catalog',
            'category_name': 'Недоступная категория',
            'possible_causes': [],
            'safe_actions': [],
            'clarifying_questions': [],
            'required_skills': [],
            'urgency': 'normal',
            'needs_specialist': True,
            'disclaimer': 'Ответ предварительный.',
        }
        response = self.client.post(
            '/api/ai/assistant/quick-ask/',
            {'text': 'Не работает кран', 'language': 'ru'},
            format='json',
        )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.data['analysis']['category_slug'], '')
        self.assertEqual(response.data['analysis']['category_name'], '')

    def test_price_estimate_uses_market_data(self):
        svc = Service.objects.create(category=self.cat, name='Ремонт крана', slug='tap-fix', base_price=5000)
        res = self.client.post('/api/ai/price-estimates/create/', {'service_id': svc.id, 'description': 'Течет кран', 'quantity': 1}, format='json')
        self.assertEqual(res.status_code, 201)
        self.assertTrue(float(res.data['min_price']) > 0)
        self.assertTrue(float(res.data['max_price']) >= float(res.data['min_price']))
        self.assertTrue(res.data['is_preliminary'])
        self.assertEqual(PriceEstimate.objects.filter(user=self.user).count(), 1)

    def test_price_estimate_does_not_invent_a_fallback_price(self):
        service = Service.objects.create(category=self.cat, name='Услуга без цены', slug='unpriced')
        response = self.client.post(
            '/api/ai/price-estimates/create/',
            {'service_id': service.id, 'description': 'Нужен осмотр'},
            format='json',
        )
        self.assertEqual(response.status_code, 409)
        self.assertEqual(PriceEstimate.objects.filter(user=self.user).count(), 0)

    def test_price_estimate_is_added_to_the_conversation(self):
        svc = Service.objects.create(category=self.cat, name='Ремонт крана 2', slug='tap-fix-2', base_price=5000)
        conv = AssistantConversation.objects.create(user=self.user, title='Фото')
        other = User.objects.create_user(username='u2', email='u2@test.com', password='StrongPass123')
        foreign = AssistantConversation.objects.create(user=other, title='Чужой')
        res = self.client.post('/api/ai/price-estimates/create/', {'service_id': svc.id, 'conversation_id': conv.id}, format='json')
        self.assertEqual(res.status_code, 201)
        msg = conv.messages.get()
        self.assertEqual(msg.structured_data['type'], 'price_estimate')
        res = self.client.post('/api/ai/price-estimates/create/', {'service_id': svc.id, 'conversation_id': foreign.id}, format='json')
        self.assertEqual(res.status_code, 201)
        self.assertEqual(foreign.messages.count(), 0)

    def test_price_estimate_counts_subcategory_prices_for_a_parent_category(self):
        parent = Category.objects.create(name='Родитель', slug='parent-x')
        child = Category.objects.create(name='Ребёнок', slug='child-x', parent=parent)
        svc = Service.objects.create(category=child, name='Услуга', slug='svc-x', base_price=4000)
        pro_user = User.objects.create_user(username='p1', email='p1@test.com', password='StrongPass123', is_provider=True)
        profile = ProviderProfile.objects.get_or_create(user=pro_user)[0]
        from catalog.models import ProviderService
        ProviderService.objects.create(provider=profile, service=svc, price=4500, is_active=True)
        res = self.client.post('/api/ai/price-estimates/create/', {'category_id': parent.id}, format='json')
        self.assertEqual(res.status_code, 201, res.data)
