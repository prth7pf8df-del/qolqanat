
from rest_framework import generics, permissions, viewsets
from rest_framework.decorators import action
from rest_framework.response import Response
from django_filters.rest_framework import DjangoFilterBackend
from rest_framework.filters import SearchFilter, OrderingFilter
from django.db.models import Q

from .models import Category, Service, ProviderService, Address
from .serializers import (
    CategorySerializer, CategoryDetailSerializer, ServiceSerializer,
    ProviderServiceSerializer, ProviderServiceWriteSerializer, AddressSerializer
)
from accounts.models import ProviderProfile
from accounts.serializers import ProviderProfileSerializer


class CategoryViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Category.objects.all()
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
    filterset_fields = ['category', 'category__slug']
    search_fields = ['name', 'description', 'category__name']
    ordering_fields = ['base_price', 'name']


class ProviderListView(generics.ListAPIView):
    serializer_class = ProviderProfileSerializer
    permission_classes = [permissions.AllowAny]
    filter_backends = [SearchFilter, OrderingFilter]
    search_fields = ['display_name', 'description', 'user__first_name', 'user__last_name', 'services__service__name', 'services__service__category__name']
    ordering_fields = ['rating_avg', 'reviews_count', 'completed_orders_count']

    def get_queryset(self):
        qs = ProviderProfile.objects.select_related('user').prefetch_related('services__service__category').filter(user__is_provider=True)
        category = self.request.query_params.get('category')
        service = self.request.query_params.get('service')
        city = self.request.query_params.get('city')
        available = self.request.query_params.get('available')
        min_rating = self.request.query_params.get('min_rating')
        ordering = self.request.query_params.get('ordering')

        if category:
            qs = qs.filter(services__service__category__slug=category)
        if service:
            qs = qs.filter(services__service_id=service)
        if city:
            qs = qs.filter(city__icontains=city)
        if available == 'true':
            qs = qs.filter(is_available=True)
        if min_rating:
            try:
                qs = qs.filter(rating_avg__gte=float(min_rating))
            except ValueError:
                pass
        qs = qs.distinct()
        if not ordering:
            qs = qs.order_by('-rating_avg', '-reviews_count')
        return qs


class MyProviderServiceViewSet(viewsets.ModelViewSet):
    serializer_class = ProviderServiceSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        profile = getattr(self.request.user, 'provider_profile', None)
        if not profile:
            return ProviderService.objects.none()
        return ProviderService.objects.filter(provider=profile).select_related('service', 'service__category')

    def get_serializer_class(self):
        if self.action in ['create', 'update', 'partial_update']:
            return ProviderServiceWriteSerializer
        return ProviderServiceSerializer

    def perform_create(self, serializer):
        profile, _ = ProviderProfile.objects.get_or_create(user=self.request.user, defaults={'display_name': self.request.user.username})
        self.request.user.is_provider = True
        self.request.user.save(update_fields=['is_provider'])
        serializer.save(provider=profile)


class AddressViewSet(viewsets.ModelViewSet):
    serializer_class = AddressSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Address.objects.filter(user=self.request.user)

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)
