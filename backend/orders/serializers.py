
from rest_framework import serializers
from django.db import transaction
from .models import Order, OrderPhoto, OrderStatusHistory
from catalog.models import ProviderService, Service
from catalog.serializers import ServiceSerializer, AddressSerializer, ProviderServiceSerializer
from accounts.serializers import ProviderProfileSerializer
from accounts.models import ProviderProfile


class OrderPhotoSerializer(serializers.ModelSerializer):
    class Meta:
        model = OrderPhoto
        fields = ['id', 'image', 'uploaded_at']


class OrderStatusHistorySerializer(serializers.ModelSerializer):
    changed_by_name = serializers.SerializerMethodField()

    class Meta:
        model = OrderStatusHistory
        fields = ['id', 'old_status', 'new_status', 'changed_by', 'changed_by_name', 'note', 'created_at']

    def get_changed_by_name(self, obj):
        if not obj.changed_by:
            return None
        name = f"{obj.changed_by.first_name} {obj.changed_by.last_name}".strip()
        return name or obj.changed_by.email


class OrderSerializer(serializers.ModelSerializer):
    service_detail = ServiceSerializer(source='service', read_only=True)
    provider_detail = ProviderProfileSerializer(source='provider', read_only=True)
    address_detail = AddressSerializer(source='address', read_only=True)
    provider_service_detail = ProviderServiceSerializer(source='provider_service', read_only=True)
    photos = OrderPhotoSerializer(many=True, read_only=True)
    status_history = OrderStatusHistorySerializer(many=True, read_only=True)
    customer_name = serializers.SerializerMethodField()
    customer_phone = serializers.CharField(source='customer.phone', read_only=True)
    has_review = serializers.SerializerMethodField()

    class Meta:
        model = Order
        fields = [
            'id', 'customer', 'customer_name', 'customer_phone', 'provider', 'provider_detail',
            'provider_service', 'provider_service_detail',
            'service', 'service_detail', 'address', 'address_detail', 'address_text',
            'description', 'scheduled_date', 'scheduled_time', 'price', 'status',
            'cancel_reason', 'is_emergency', 'ai_analysis', 'property', 'equipment', 'created_at', 'updated_at', 'photos', 'status_history', 'has_review'
        ]
        read_only_fields = ['id', 'customer', 'status', 'cancel_reason', 'created_at', 'updated_at', 'provider_service']

    def get_customer_name(self, obj):
        name = f"{obj.customer.first_name} {obj.customer.last_name}".strip()
        return name or obj.customer.email

    def get_has_review(self, obj):
        try:
            _ = obj.review
            return True
        except Exception:
            return False


class OrderCreateSerializer(serializers.ModelSerializer):
    provider = serializers.PrimaryKeyRelatedField(
        queryset=ProviderProfile.objects.filter(user__is_provider=True),
    )
    service = serializers.PrimaryKeyRelatedField(
        queryset=Service.objects.filter(is_active=True),
    )
    provider_service = serializers.PrimaryKeyRelatedField(
        queryset=ProviderService.objects.filter(is_active=True, service__is_active=True),
        required=False,
        allow_null=True,
    )

    class Meta:
        model = Order
        fields = [
            'provider', 'service', 'provider_service', 'address', 'address_text',
            'description', 'scheduled_date', 'scheduled_time', 'is_emergency',
            'ai_analysis', 'property', 'equipment',
        ]

    def validate(self, attrs):
        provider = attrs.get('provider')
        service = attrs.get('service')
        offer = attrs.get('provider_service')
        if provider and not provider.is_available:
            raise serializers.ValidationError({'provider': 'Специалист сейчас не принимает заказы.'})
        if offer is None and provider and service:
            offer = ProviderService.objects.filter(
                provider=provider,
                service=service,
                is_active=True,
                service__is_active=True,
            ).first()
        if offer is None:
            raise serializers.ValidationError({'service': 'У этого специалиста нет активного предложения для выбранной услуги.'})
        if provider and offer.provider_id != provider.id:
            raise serializers.ValidationError({'provider_service': 'Предложение принадлежит другому специалисту.'})
        if service and offer.service_id != service.id:
            raise serializers.ValidationError({'service': 'Выбранное предложение относится к другой услуге.'})
        if not offer.provider.user.is_provider or not offer.provider.is_available:
            raise serializers.ValidationError({'provider': 'Специалист сейчас не принимает заказы.'})
        attrs['provider'] = offer.provider
        attrs['service'] = offer.service
        attrs['provider_service'] = offer
        prop = attrs.get('property')
        equip = attrs.get('equipment')
        user = self.context['request'].user
        address = attrs.get('address')
        if address and address.user_id != user.id:
            raise serializers.ValidationError({'address': 'Вы можете выбрать только свой адрес.'})
        if prop and prop.user_id != user.id:
            raise serializers.ValidationError({'property': 'Вы можете связать заказ только со своим объектом.'})
        if equip and equip.property.user_id != user.id:
            raise serializers.ValidationError({'equipment': 'Вы можете выбрать технику только из своего объекта.'})
        if prop and equip and equip.property_id != prop.id:
            raise serializers.ValidationError({'equipment': 'Выбранная техника не принадлежит указанному объекту.'})
        return attrs

    @transaction.atomic
    def create(self, validated_data):
        request = self.context['request']
        offer = ProviderService.objects.select_for_update().select_related(
            'provider__user', 'service',
        ).get(pk=validated_data['provider_service'].pk)
        if not offer.is_active or not offer.service.is_active or not offer.provider.is_available or not offer.provider.user.is_provider:
            raise serializers.ValidationError({'provider_service': 'Предложение больше недоступно.'})
        if offer.pricing_type == ProviderService.PRICE_FIXED:
            agreed_price = offer.price
        else:
            agreed_price = 0
        validated_data['provider'] = offer.provider
        validated_data['service'] = offer.service
        validated_data['provider_service'] = offer
        validated_data['price'] = agreed_price
        order = Order.objects.create(customer=request.user, **validated_data)
        OrderStatusHistory.objects.create(order=order, old_status='', new_status=Order.STATUS_PENDING, changed_by=request.user, note='Заказ создан')
        # create conversation for order
        from chatapp.models import Conversation
        Conversation.objects.get_or_create(order=order, defaults={
            'customer': order.customer,
            'provider': order.provider,
        })
        # notify provider
        from notifications.services import create_notification
        create_notification(
            user=order.provider.user,
            title='Новый заказ',
            body=f'Вам поступил новый заказ #{order.id}.',
            type='new_order',
            data={'order_id': order.id}
        )
        return order


class OrderStatusUpdateSerializer(serializers.Serializer):
    status = serializers.ChoiceField(choices=['accepted', 'in_progress', 'completed', 'cancelled'])
    note = serializers.CharField(required=False, allow_blank=True, default='')
