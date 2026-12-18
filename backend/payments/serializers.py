from rest_framework import serializers
from .models import Payment


class PaymentSerializer(serializers.ModelSerializer):
    order_id = serializers.IntegerField(source='order.id', read_only=True)

    class Meta:
        model = Payment
        fields = [
            'id', 'order', 'order_id', 'user', 'amount', 'platform_fee', 'provider_amount',
            'method', 'provider', 'provider_payment_id', 'checkout_url', 'status',
            'is_test', 'webhook_verified', 'note', 'created_at', 'updated_at'
        ]
        read_only_fields = fields


class PaymentCreateSerializer(serializers.Serializer):
    order = serializers.IntegerField()
    method = serializers.ChoiceField(choices=['card_test', 'cash', 'external_checkout'], default='card_test')
