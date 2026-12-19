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


class _FakeResponse:
    def __init__(self, status_code, content='{"reply": "ok"}'):
        self.status_code = status_code
        self.text = 'error' if status_code >= 400 else content
        self._content = content

    def json(self):
        return {'choices': [{'message': {'content': self._content}}]}


@patch.dict('os.environ', {'GEMINI_API_KEY': 'AIza-test', 'AI_API_KEY': '', 'AI_MODEL': '', 'AI_API_BASE_URL': '', 'AI_FALLBACK_MODEL': ''})
class AiFallbackTests(APITestCase):
    def _models(self, mock_post):
        return [c.kwargs['json']['model'] for c in mock_post.call_args_list]

    @patch('ai_assistant.services.requests.post')
    def test_primary_model_answer_is_used(self, mock_post):
        from . import services
        mock_post.return_value = _FakeResponse(200)
        self.assertEqual(services.assistant_reply('Течёт кран', [])['reply'], 'ok')
        self.assertEqual(self._models(mock_post), ['gemini-3.6-flash'])

    @patch('ai_assistant.services.requests.post')
    def test_overloaded_model_falls_back_to_lite(self, mock_post):
        from . import services
        mock_post.side_effect = [_FakeResponse(503), _FakeResponse(200)]
        self.assertEqual(services.assistant_reply('Течёт кран', [])['reply'], 'ok')
        self.assertEqual(self._models(mock_post), ['gemini-3.6-flash', 'gemini-3.1-flash-lite'])

    @patch('ai_assistant.services.requests.post')
    def test_timeout_falls_back_to_lite(self, mock_post):
        import requests
        from . import services
        mock_post.side_effect = [requests.Timeout('slow'), _FakeResponse(200)]
        self.assertEqual(services.assistant_reply('Течёт кран', [])['reply'], 'ok')
        self.assertEqual(self._models(mock_post), ['gemini-3.6-flash', 'gemini-3.1-flash-lite'])

    @patch('ai_assistant.services.requests.post')
    def test_bad_request_is_not_retried(self, mock_post):
        from . import services
        mock_post.return_value = _FakeResponse(400)
        with self.assertRaises(services.AIServiceError):
            services.assistant_reply('Течёт кран', [])
        self.assertEqual(mock_post.call_count, 1)

    @patch('ai_assistant.services.requests.post')
    def test_both_models_failing_raises(self, mock_post):
        from . import services
        mock_post.return_value = _FakeResponse(503)
        with self.assertRaises(services.AIServiceError):
            services.assistant_reply('Течёт кран', [])
        self.assertEqual(mock_post.call_count, 2)
