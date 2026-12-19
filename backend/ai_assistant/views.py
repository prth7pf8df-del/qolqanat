
import mimetypes
from django.utils import timezone
from django.db.models import Avg, Count, Q
from rest_framework.throttling import ScopedRateThrottle
from rest_framework import generics, permissions, status
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework.parsers import MultiPartParser, FormParser, JSONParser

from .models import AssistantConversation, AssistantMessage, ProblemAnalysis, PriceEstimate
from .serializers import (
    AssistantConversationSerializer, AssistantConversationListSerializer, AssistantMessageSerializer,
    QuickAskSerializer, VisionAnalyzeSerializer, ProblemAnalysisSerializer,
    PriceEstimateRequestSerializer, PriceEstimateSerializer
)
from .services import assistant_reply, analyze_image, AIServiceError
from catalog.models import Category, Service, ProviderService
from orders.models import Order


def _check_rate_limit(user, limit=30):
    # simple daily limit
    today = timezone.localdate()
    count = AssistantMessage.objects.filter(conversation__user=user, role='user', created_at__date=today).count()
    return count < limit


class AssistantConversationListCreateView(generics.ListCreateAPIView):
    permission_classes = [permissions.IsAuthenticated]
    def get_serializer_class(self):
        return AssistantConversationListSerializer if self.request.method == 'GET' else AssistantConversationSerializer
    def get_queryset(self):
        return AssistantConversation.objects.filter(user=self.request.user).prefetch_related('messages')
    def perform_create(self, serializer):
        serializer.save(user=self.request.user)


class AssistantConversationDetailView(generics.RetrieveAPIView):
    permission_classes = [permissions.IsAuthenticated]
    serializer_class = AssistantConversationSerializer
    def get_queryset(self):
        return AssistantConversation.objects.filter(user=self.request.user).prefetch_related('messages')


def _city_filter(city):
    # Pros are suggested from the user's city only, when the app sends it.
    city = (city or '').strip()
    return {'city__icontains': city} if city else {}


class QuickAskView(APIView):
    permission_classes = [permissions.IsAuthenticated]
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = 'ai'

    def post(self, request):
        ser = QuickAskSerializer(data=request.data)
        ser.is_valid(raise_exception=True)
        text = ser.validated_data['text'].strip()
        language = ser.validated_data.get('language', 'ru')
        conv_id = ser.validated_data.get('conversation_id')
        if not text:
            return Response({'detail': 'Введите сообщение.'}, status=400)
        if not _check_rate_limit(request.user):
            return Response({'detail': 'Дневной лимит AI-запросов исчерпан. Попробуйте завтра.'}, status=429)

        if conv_id:
            conv = AssistantConversation.objects.filter(id=conv_id, user=request.user).first()
            if not conv:
                return Response({'detail': 'Диалог не найден.'}, status=404)
        else:
            title = text[:60]
            conv = AssistantConversation.objects.create(user=request.user, title=title, language=language)

        AssistantMessage.objects.create(conversation=conv, role='user', content=text)
        history = list(conv.messages.order_by('created_at').values('role', 'content'))
        try:
            ai = assistant_reply(text, history=history[:-1], language=language)
        except AIServiceError as e:
            return Response({'detail': str(e)}, status=503)

        if not Category.objects.filter(slug=ai.get('category_slug', '')).exists():
            ai['category_slug'] = ''
            ai['category_name'] = ''

        msg = AssistantMessage.objects.create(
            conversation=conv,
            role='assistant',
            content=ai.get('reply', ''),
            structured_data=ai,
        )
        conv.updated_at = timezone.now()
        conv.save(update_fields=['updated_at'])

        # attach to lightweight diagnosis record (text-based)
        ProblemAnalysis.objects.create(
            user=request.user,
            conversation=conv,
            input_text=text,
            possible_problem=ai.get('reply', '')[:255],
            possible_causes=ai.get('possible_causes') or [],
            recommended_category=ai.get('category_name', '') or '',
            recommended_category_slug=ai.get('category_slug', '') or '',
            required_skills=ai.get('required_skills') or [],
            urgency=ai.get('urgency', 'normal') or 'normal',
            safe_initial_actions=ai.get('safe_actions') or [],
            additional_questions=ai.get('clarifying_questions') or [],
            confidence=0.0,
            disclaimer=ai.get('disclaimer', ''),
            raw_response=ai,
        )

        # Find matching providers by category slug
        matched_providers = []
        slug = ai.get('category_slug')
        if slug:
            from accounts.serializers import ProviderProfileSerializer
            from accounts.models import ProviderProfile
            qs = ProviderProfile.objects.filter(user__is_provider=True, is_available=True).filter(Q(services__service__category__slug=slug) | Q(services__service__category__parent__slug=slug)).filter(**_city_filter(ser.validated_data.get('city'))).select_related('user').prefetch_related('services__service__category').distinct()[:5]
            matched_providers = ProviderProfileSerializer(qs, many=True, context={'request': request}).data

        return Response({
            'conversation_id': conv.id,
            'message': AssistantMessageSerializer(msg).data,
            'analysis': ai,
            'matched_providers': matched_providers,
        })


class VisionAnalyzeView(APIView):
    permission_classes = [permissions.IsAuthenticated]
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = 'ai'
    parser_classes = [MultiPartParser, FormParser]

    def post(self, request):
        ser = VisionAnalyzeSerializer(data=request.data)
        ser.is_valid(raise_exception=True)
        text = ser.validated_data.get('text', '')
        language = ser.validated_data.get('language', 'ru')
        conv_id = ser.validated_data.get('conversation_id')
        image = request.FILES.get('image')
        if not image:
            return Response({'detail': 'Загрузите изображение.'}, status=400)
        if image.size > 8 * 1024 * 1024:
            return Response({'detail': 'Файл слишком большой (макс. 8 МБ).'}, status=400)
        mime = image.content_type or mimetypes.guess_type(image.name)[0] or 'image/jpeg'
        if not mime.startswith('image/'):
            return Response({'detail': 'Поддерживаются только изображения.'}, status=400)
        if not _check_rate_limit(request.user):
            return Response({'detail': 'Дневной лимит AI-запросов исчерпан. Попробуйте завтра.'}, status=429)

        try:
            ai = analyze_image(image.read(), mime, user_text=text, language=language)
        except AIServiceError as e:
            return Response({'detail': str(e)}, status=503)

        if not Category.objects.filter(slug=ai.get('recommended_category_slug', '')).exists():
            ai['recommended_category_slug'] = ''
            ai['recommended_category'] = ''

        conv = None
        if conv_id:
            conv = AssistantConversation.objects.filter(id=conv_id, user=request.user).first()
        if not conv:
            conv = AssistantConversation.objects.create(user=request.user, title=(text or ai.get('possible_problem','Фото-анализ'))[:60], language=language)
        # save messages
        AssistantMessage.objects.create(conversation=conv, role='user', content=text or '[Фото проблемы]')
        AssistantMessage.objects.create(conversation=conv, role='assistant', content=ai.get('possible_problem',''), structured_data=ai)

        analysis = ProblemAnalysis.objects.create(
            user=request.user,
            conversation=conv,
            input_text=text,
            image=image,
            detected_object=ai.get('detected_object', ''),
            possible_problem=ai.get('possible_problem', ''),
            possible_causes=ai.get('possible_causes') or [],
            recommended_category=ai.get('recommended_category', ''),
            recommended_category_slug=ai.get('recommended_category_slug', ''),
            required_skills=ai.get('required_skills') or [],
            urgency=ai.get('urgency', 'normal') or 'normal',
            safe_initial_actions=ai.get('safe_initial_actions') or [],
            additional_questions=ai.get('additional_questions') or [],
            confidence=ai.get('confidence', 0) or 0,
            disclaimer=ai.get('disclaimer', ''),
            raw_response=ai,
        )

        matched_providers = []
        slug = ai.get('recommended_category_slug')
        if slug:
            from accounts.serializers import ProviderProfileSerializer
            from accounts.models import ProviderProfile
            qs = ProviderProfile.objects.filter(user__is_provider=True, is_available=True).filter(Q(services__service__category__slug=slug) | Q(services__service__category__parent__slug=slug)).filter(**_city_filter(ser.validated_data.get('city'))).select_related('user').prefetch_related('services__service__category').distinct()[:5]
            matched_providers = ProviderProfileSerializer(qs, many=True, context={'request': request}).data

        return Response({
            'conversation_id': conv.id,
            'analysis': ProblemAnalysisSerializer(analysis, context={'request': request}).data,
            'matched_providers': matched_providers,
        }, status=201)


class ProblemAnalysisListView(generics.ListAPIView):
    permission_classes = [permissions.IsAuthenticated]
    serializer_class = ProblemAnalysisSerializer
    def get_queryset(self):
        return ProblemAnalysis.objects.filter(user=self.request.user)


class PriceEstimateView(APIView):
    permission_classes = [permissions.IsAuthenticated]
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = 'ai'

    def post(self, request):
        ser = PriceEstimateRequestSerializer(data=request.data)
        ser.is_valid(raise_exception=True)
        data = ser.validated_data
        category = Category.objects.filter(id=data['category_id']).first() if data.get('category_id') else None
        service = Service.objects.filter(id=data['service_id']).select_related('category').first() if data.get('service_id') else None
        if service and not category:
            category = service.category

        # Collect real market data
        provider_prices = ProviderService.objects.filter(is_active=True)
        if service:
            provider_prices = provider_prices.filter(service=service)
        elif category:
            # A top-level category holds its services in subcategories.
            provider_prices = provider_prices.filter(Q(service__category=category) | Q(service__category__parent=category))
        provider_prices = provider_prices.values_list('price', flat=True)
        prices = [float(p) for p in provider_prices]
        providers_count = len(prices)

        completed_orders = Order.objects.filter(status=Order.STATUS_COMPLETED)
        if service:
            completed_orders = completed_orders.filter(service=service)
        elif category:
            completed_orders = completed_orders.filter(Q(service__category=category) | Q(service__category__parent=category))
        orders_count = completed_orders.count()
        avg_order_price = completed_orders.aggregate(avg=Avg('price'))['avg']
        avg_order_price = float(avg_order_price) if avg_order_price else None

        # Base price logic (transparent, rule-based)
        base = None
        factors = []
        if prices:
            base = sum(prices) / len(prices)
            factors.append(f'Основано на ценах специалистов ({providers_count} предложений).')
        if avg_order_price:
            # blend
            base = (base + avg_order_price) / 2 if base else avg_order_price
            factors.append(f'Учтена средняя цена завершённых заказов ({orders_count}).')
        if service and service.base_price:
            service_base = float(service.base_price)
            base = (base + service_base) / 2 if base else service_base
            factors.append(f'Учтена базовая цена услуги: {service_base:.0f} ₸.')
        if base is None:
            return Response(
                {'detail': 'Пока недостаточно опубликованных цен или завершённых заказов для оценки. Запросите цену у специалиста.'},
                status=409,
            )

        # Adjustments
        area = data.get('area_sqm')
        quantity = data.get('quantity')
        hours = data.get('estimated_hours')
        complexity_multiplier = 1.0
        if area:
            # assume base covers ~20 sqm; scale gently
            complexity_multiplier *= max(0.7, min(3.0, area / 20.0))
            factors.append(f'Площадь/объём: {area} (влияет на трудозатраты).')
        if quantity:
            complexity_multiplier *= max(0.7, min(3.0, quantity / 1.0))
            factors.append(f'Количество: {quantity}.')
        if hours:
            labor = hours * 2500  # transparent hourly baseline
            factors.append(f'Оценка трудозатрат: {hours} ч × 2500 ₸.')
        else:
            labor = base * 0.7 * complexity_multiplier
            factors.append('Трудозатраты оценены по среднему времени для категории.')

        materials = base * 0.2 if category and category.slug in ['plumbing', 'electrical', 'appliance-repair', 'furniture-assembly'] else base * 0.1
        if category and category.slug in ['cleaning']:
            materials = base * 0.05
            factors.append('Материалы/средства обычно минимальны для уборки.')
        else:
            factors.append('Материалы оценены ориентировочно; точная стоимость зависит от выбранных материалов.')

        additional = base * 0.1
        factors.append('Дополнительные расходы (выезд/мелкие расходники) заложены ориентировочно.')

        subtotal = labor + materials + additional
        min_price = round(subtotal * 0.85, -2)
        max_price = round(subtotal * 1.25, -2)
        if min_price < 1000: min_price = 1000
        if max_price < min_price: max_price = min_price

        needs_inspection = bool((not prices and not avg_order_price) or (category and category.slug in ['appliance-repair', 'electrical', 'plumbing']))
        if needs_inspection:
            factors.append('Для точной цены может потребоваться осмотр специалиста.')

        estimate = PriceEstimate.objects.create(
            user=request.user,
            category=category,
            service=service,
            description=data.get('description', ''),
            area_sqm=area,
            quantity=quantity,
            estimated_hours=hours,
            region=data.get('region', 'Кызылорда'),
            min_price=min_price,
            max_price=max_price,
            labor_cost=round(labor, 2),
            materials_cost=round(materials, 2),
            additional_costs=round(additional, 2),
            factors=factors,
            needs_inspection=needs_inspection,
            is_preliminary=True,
            based_on_orders_count=orders_count,
            based_on_providers_count=providers_count,
            raw_breakdown={'base': base, 'complexity_multiplier': complexity_multiplier},
        )
        payload = PriceEstimateSerializer(estimate).data
        conv_id = data.get('conversation_id')
        conv = AssistantConversation.objects.filter(id=conv_id, user=request.user).first() if conv_id else None
        if conv:
            AssistantMessage.objects.create(
                conversation=conv,
                role='assistant',
                content=f'Примерная цена: {min_price:.0f}–{max_price:.0f} ₸',
                structured_data={'type': 'price_estimate', **{k: payload.get(k) for k in (
                    'min_price', 'max_price', 'labor_cost', 'materials_cost', 'additional_costs',
                    'needs_inspection', 'factors', 'based_on_orders_count', 'based_on_providers_count')}},
            )
            conv.save(update_fields=['updated_at'])
        return Response(payload, status=201)


class PriceEstimateListView(generics.ListAPIView):
    permission_classes = [permissions.IsAuthenticated]
    serializer_class = PriceEstimateSerializer
    def get_queryset(self):
        return PriceEstimate.objects.filter(user=self.request.user)
