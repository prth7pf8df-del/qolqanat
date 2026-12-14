
from rest_framework import serializers
from .models import Order, OrderPhoto, OrderStatusHistory
from catalog.serializers import ServiceSerializer, AddressSerializer
from accounts.serializers import ProviderProfileSerializer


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
    photos = OrderPhotoSerializer(many=True, read_only=True)
    status_history = OrderStatusHistorySerializer(many=True, read_only=True)
    customer_name = serializers.SerializerMethodField()
    customer_phone = serializers.CharField(source='customer.phone', read_only=True)
    has_review = serializers.SerializerMethodField()

    class Meta:
        model = Order
        fields = [
            'id', 'customer', 'customer_name', 'customer_phone', 'provider', 'provider_detail',
            'service', 'service_detail', 'address', 'address_detail', 'address_text',
            'description', 'scheduled_date', 'scheduled_time', 'price', 'status',
            'cancel_reason', 'created_at', 'updated_at', 'photos', 'status_history', 'has_review'
        ]
        read_only_fields = ['id', 'customer', 'status', 'cancel_reason', 'created_at', 'updated_at']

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
    class Meta:
        model = Order
        fields = ['provider', 'service', 'address', 'address_text', 'description', 'scheduled_date', 'scheduled_time', 'price']

    def validate(self, attrs):
        provider = attrs.get('provider')
        service = attrs.get('service')
        if provider and not provider.user.is_provider:
            raise serializers.ValidationError({'provider': 'Выбранный пользователь не является специалистом.'})
        # ensure provider offers the service (if provider services exist)
        if provider and service:
            has_service = provider.services.filter(service=service, is_active=True).exists()
            # allow if provider has no services configured yet? no, enforce
            if not has_service:
                # fallback: allow if service exists at all but warn; better enforce
                raise serializers.ValidationError({'service': 'Этот специалист не оказывает выбранную услугу.'})
        return attrs

    def create(self, validated_data):
        request = self.context['request']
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
