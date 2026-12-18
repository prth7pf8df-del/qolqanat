
from rest_framework import serializers
from .models import Category, Service, ProviderService, Address


class ServiceSerializer(serializers.ModelSerializer):
    category_name = serializers.CharField(source='category.name', read_only=True)
    category_slug = serializers.CharField(source='category.slug', read_only=True)

    class Meta:
        model = Service
        fields = ['id', 'name', 'slug', 'description', 'translations', 'image_asset', 'icon_asset', 'base_price', 'pricing_type', 'price_unit', 'is_active', 'category', 'category_name', 'category_slug']


class CategorySerializer(serializers.ModelSerializer):
    services_count = serializers.IntegerField(source='services.count', read_only=True)
    parent = serializers.PrimaryKeyRelatedField(read_only=True)

    class Meta:
        model = Category
        fields = ['id', 'name', 'slug', 'icon', 'description', 'translations', 'image_asset', 'icon_asset', 'order', 'parent', 'services_count']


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
        fields = [
            'id', 'service', 'service_name', 'category_id', 'category_name',
            'price', 'pricing_type', 'price_unit', 'description',
            'experience_years', 'is_active', 'created_at',
        ]
        read_only_fields = ['id', 'service_name', 'category_id', 'category_name', 'created_at']


class ProviderServiceWriteSerializer(serializers.ModelSerializer):
    service = serializers.PrimaryKeyRelatedField(
        queryset=Service.objects.filter(is_active=True),
    )
    price = serializers.DecimalField(max_digits=10, decimal_places=2, min_value=0, required=False, default=0)

    class Meta:
        model = ProviderService
        fields = [
            'id', 'service', 'price', 'pricing_type', 'price_unit',
            'description', 'experience_years', 'is_active', 'created_at',
        ]
        read_only_fields = ['id', 'created_at']

    def validate(self, attrs):
        request = self.context['request']
        service = attrs.get('service', getattr(self.instance, 'service', None))
        if service is None or not service.is_active:
            raise serializers.ValidationError({'service': 'Услуга недоступна в каталоге.'})

        profile = getattr(request.user, 'provider_profile', None)

        if profile is not None:
            duplicate = ProviderService.objects.filter(provider=profile, service=service)
            if self.instance is not None:
                duplicate = duplicate.exclude(pk=self.instance.pk)
            if duplicate.exists():
                raise serializers.ValidationError({'service': 'Это предложение уже добавлено.'})

        pricing_type = attrs.get(
            'pricing_type',
            getattr(self.instance, 'pricing_type', ProviderService.PRICE_FIXED),
        )
        price = attrs.get('price', getattr(self.instance, 'price', 0))
        if pricing_type == ProviderService.PRICE_FIXED and price <= 0:
            raise serializers.ValidationError({'price': 'Укажите положительную фиксированную цену.'})
        if pricing_type == ProviderService.PRICE_ON_REQUEST:
            attrs['price'] = 0
        return attrs


class AddressSerializer(serializers.ModelSerializer):
    class Meta:
        model = Address
        fields = ['id', 'label', 'city', 'street', 'apartment', 'entrance', 'floor', 'comment', 'latitude', 'longitude', 'is_default', 'created_at']
        read_only_fields = ['id', 'created_at']
