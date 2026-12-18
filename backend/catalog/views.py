
from rest_framework import generics, permissions, viewsets
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework import status
from django.db import transaction
from django_filters.rest_framework import DjangoFilterBackend
from rest_framework.filters import SearchFilter, OrderingFilter
from django.db.models import Min, Q
import django_filters

from .models import Category, Service, ProviderService, Address
from .serializers import (
    CategorySerializer, CategoryDetailSerializer, ServiceSerializer,
    ProviderServiceSerializer, ProviderServiceWriteSerializer, AddressSerializer
)
from accounts.models import ProviderProfile
from accounts.serializers import ProviderProfileSerializer


class CategoryViewSet(viewsets.ReadOnlyModelViewSet):
    # Keep legacy empty category rows in the database for compatibility, but
    # do not send dead ends into the public catalogue navigation.
    queryset = Category.objects.filter(
        Q(services__is_active=True) | Q(children__services__is_active=True),
    ).distinct()
    permission_classes = [permissions.AllowAny]
    lookup_field = 'slug'

    def get_serializer_class(self):
        if self.action == 'retrieve':
            return CategoryDetailSerializer
        return CategorySerializer


class ServiceViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Service.objects.filter(is_active=True).select_related('category')
    serializer_class = ServiceSerializer
    permission_classes = [permissions.AllowAny]
    filter_backends = [DjangoFilterBackend, SearchFilter, OrderingFilter]
    search_fields = ['name', 'description', 'category__name']
    ordering_fields = ['base_price', 'name']

    def filter_queryset(self, queryset):
        category_slug = self.request.query_params.get('category__slug')
        category_id = self.request.query_params.get('category')
        if category_slug:
            category = Category.objects.filter(slug=category_slug).first()
            if category is None:
                return queryset.none()
            queryset = queryset.filter(
                Q(category_id=category.id) | Q(category__parent_id=category.id),
            )
        elif category_id:
            try:
                parsed_id = int(category_id)
            except (TypeError, ValueError):
                return queryset.none()
            queryset = queryset.filter(
                Q(category_id=parsed_id) | Q(category__parent_id=parsed_id),
            )
        return super().filter_queryset(queryset)


class ProviderFilterSet(django_filters.FilterSet):
    min_rating = django_filters.NumberFilter(field_name='rating_avg', lookup_expr='gte')
    min_experience = django_filters.NumberFilter(field_name='experience_years', lookup_expr='gte')
    city = django_filters.CharFilter(field_name='city', lookup_expr='icontains')
    available = django_filters.BooleanFilter(field_name='is_available')
    verified = django_filters.BooleanFilter(field_name='is_verified')
    min_price = django_filters.NumberFilter(method='filter_min_price')
    max_price = django_filters.NumberFilter(method='filter_max_price')

    class Meta:
        model = ProviderProfile
        fields = []

    @staticmethod
    def _with_min_price(queryset):
        return queryset.annotate(
            _minimum_service_price=Min(
                'services__price',
                filter=Q(services__is_active=True, services__pricing_type=ProviderService.PRICE_FIXED),
            ),
        )

    def filter_min_price(self, queryset, name, value):
        return self._with_min_price(queryset).filter(_minimum_service_price__gte=value)

    def filter_max_price(self, queryset, name, value):
        return self._with_min_price(queryset).filter(_minimum_service_price__lte=value)


class ProviderListView(generics.ListAPIView):
    serializer_class = ProviderProfileSerializer
    permission_classes = [permissions.AllowAny]
    filter_backends = [DjangoFilterBackend, SearchFilter, OrderingFilter]
    filterset_class = ProviderFilterSet
    search_fields = ['display_name', 'description', 'user__first_name', 'user__last_name', 'services__service__name', 'services__service__category__name']
    ordering_fields = ['rating_avg', 'reviews_count', 'completed_orders_count', 'experience_years']
    ordering = ['-rating_avg', '-reviews_count']

    def get_queryset(self):
        qs = ProviderProfile.objects.select_related('user').prefetch_related(
            'services__service__category',
        ).filter(
            user__is_provider=True,
            services__is_active=True,
            services__service__is_active=True,
        )
        category = self.request.query_params.get('category')
        service = self.request.query_params.get('service')
        if category:
            category_obj = Category.objects.filter(slug=category).first()
            if category_obj is None:
                return qs.none()
            qs = qs.filter(
                services__is_active=True,
            ).filter(
                Q(services__service__category_id=category_obj.id)
                | Q(services__service__category__parent_id=category_obj.id),
            )
        if service:
            qs = qs.filter(services__is_active=True, services__service_id=service)
        return qs.distinct()


class MyProviderServiceViewSet(viewsets.ModelViewSet):
    serializer_class = ProviderServiceSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        if not self.request.user.is_provider:
            return ProviderService.objects.none()
        profile = getattr(self.request.user, 'provider_profile', None)
        if not profile:
            return ProviderService.objects.none()
        return ProviderService.objects.filter(provider=profile).select_related('service', 'service__category')

    def get_serializer_class(self):
        if self.action in ['create', 'update', 'partial_update']:
            return ProviderServiceWriteSerializer
        return ProviderServiceSerializer

    def perform_create(self, serializer):
        if not self.request.user.is_provider:
            from rest_framework.exceptions import PermissionDenied
            raise PermissionDenied('Сначала активируйте режим специалиста.')
        profile, _ = ProviderProfile.objects.get_or_create(user=self.request.user, defaults={'display_name': self.request.user.username})
        serializer.save(provider=profile)

    def destroy(self, request, *args, **kwargs):
        from orders.models import Order
        instance = self.get_object()
        with transaction.atomic():
            instance = ProviderService.objects.select_for_update().get(pk=instance.pk)
            active = Order.objects.filter(
                Q(provider_service=instance)
                | Q(
                    provider=instance.provider,
                    service=instance.service,
                    provider_service__isnull=True,
                ),
                status__in=[Order.STATUS_PENDING, Order.STATUS_ACCEPTED, Order.STATUS_IN_PROGRESS],
            ).exists()
            if active:
                return Response(
                    {'detail': 'Нельзя удалить предложение, пока по нему есть активные заказы. Сначала отключите его.'},
                    status=status.HTTP_409_CONFLICT,
                )
            self.perform_destroy(instance)
        return Response(status=status.HTTP_204_NO_CONTENT)


class AddressViewSet(viewsets.ModelViewSet):
    serializer_class = AddressSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Address.objects.filter(user=self.request.user)

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)
