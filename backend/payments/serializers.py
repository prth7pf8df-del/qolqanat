from rest_framework import serializers
from .models import Payment


class PaymentSerializer(serializers.ModelSerializer):
    order_id = serializers.IntegerField(source='order.id', read_only=True)

    class Meta:
        model = Payment
        fields = ['id', 'order', 'order_id', 'user', 'amount', 'method', 'status', 'is_test', 'note', 'created_at', 'updated_at']
        read_only_fields = ['id', 'user', 'status', 'is_test', 'note', 'created_at', 'updated_at']


class PaymentCreateSerializer(serializers.Serializer):
    order = serializers.IntegerField()
    method = serializers.ChoiceField(choices=['card_test', 'cash'], default='card_test')
