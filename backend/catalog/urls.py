
from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import CategoryViewSet, ServiceViewSet, ProviderListView, MyProviderServiceViewSet, AddressViewSet

router = DefaultRouter()
router.register('categories', CategoryViewSet, basename='category')
router.register('services', ServiceViewSet, basename='service')
router.register('my/provider-services', MyProviderServiceViewSet, basename='my-provider-service')
router.register('addresses', AddressViewSet, basename='address')

urlpatterns = [
    path('', include(router.urls)),
    path('providers/', ProviderListView.as_view(), name='provider-list'),
]
