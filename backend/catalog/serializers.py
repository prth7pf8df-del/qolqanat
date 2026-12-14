
from rest_framework import serializers
from .models import Category, Service, ProviderService, Address


class ServiceSerializer(serializers.ModelSerializer):
    category_name = serializers.CharField(source='category.name', read_only=True)
    category_slug = serializers.CharField(source='category.slug', read_only=True)

    class Meta:
        model = Service
        fields = ['id', 'name', 'slug', 'description', 'base_price', 'price_unit', 'is_active', 'category', 'category_name', 'category_slug']


class CategorySerializer(serializers.ModelSerializer):
    services_count = serializers.IntegerField(source='services.count', read_only=True)

    class Meta:
        model = Category
        fields = ['id', 'name', 'slug', 'icon', 'description', 'order', 'services_count']


class CategoryDetailSerializer(CategorySerializer):
    services = ServiceSerializer(many=True, read_only=True)

    class Meta(CategorySerializer.Meta):
        fields = CategorySerializer.Meta.fields + ['services']


class ProviderServiceSerializer(serializers.ModelSerializer):
    service_name = serializers.CharField(source='service.name', read_only=True)
    category_name = serializers.CharField(source='service.category.name', read_only=True)
    category_id = serializers.IntegerField(source='service.category.id', read_only=True)

    class Meta:
        model = ProviderService
        fields = ['id', 'service', 'service_name', 'category_id', 'category_name', 'price', 'price_unit', 'description', 'is_active']


class ProviderServiceWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = ProviderService
        fields = ['id', 'service', 'price', 'price_unit', 'description', 'is_active']


class AddressSerializer(serializers.ModelSerializer):
    class Meta:
        model = Address
        fields = ['id', 'label', 'city', 'street', 'apartment', 'entrance', 'floor', 'comment', 'latitude', 'longitude', 'is_default', 'created_at']
        read_only_fields = ['id', 'created_at']
