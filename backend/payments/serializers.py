from rest_framework import serializers
import datetime

from .models import Payment, SavedCard


class PaymentSerializer(serializers.ModelSerializer):
    order_id = serializers.IntegerField(source='order.id', read_only=True)

    class Meta:
        model = Payment
        fields = [
            'id', 'order', 'order_id', 'user', 'amount', 'platform_fee', 'provider_amount',
            'method', 'card', 'provider', 'provider_payment_id', 'checkout_url', 'status',
            'is_test', 'webhook_verified', 'note', 'created_at', 'updated_at'
        ]
        read_only_fields = fields


class PaymentCreateSerializer(serializers.Serializer):
    order = serializers.IntegerField()
    method = serializers.ChoiceField(choices=['card_test', 'cash', 'external_checkout'], default='card_test')
    card = serializers.IntegerField(required=False, allow_null=True)


# Fields that would carry the full card data. They are refused outright so a
# client can never make this server store them, even by mistake.
FORBIDDEN_CARD_FIELDS = ('number', 'pan', 'card_number', 'cvv', 'cvc', 'cvv2', 'security_code')


class SavedCardSerializer(serializers.ModelSerializer):
    class Meta:
        model = SavedCard
        fields = ['id', 'bank', 'brand', 'last4', 'exp_month', 'exp_year', 'is_default', 'is_test', 'provider', 'created_at']
        read_only_fields = ['id', 'is_test', 'provider', 'created_at']

    def to_internal_value(self, data):
        if hasattr(data, 'keys'):
            sent = [k for k in data.keys() if k.lower() in FORBIDDEN_CARD_FIELDS]
            if sent:
                raise serializers.ValidationError({
                    sent[0]: 'Полный номер карты и CVV не принимаются. Передайте только последние 4 цифры.',
                })
        return super().to_internal_value(data)

    def validate_last4(self, value):
        if len(value) != 4 or not value.isdigit():
            raise serializers.ValidationError('Нужны последние 4 цифры карты.')
        return value

    def validate_exp_month(self, value):
        if value is not None and not 1 <= value <= 12:
            raise serializers.ValidationError('Месяц от 1 до 12.')
        return value

    def validate(self, attrs):
        month = attrs.get('exp_month', getattr(self.instance, 'exp_month', None))
        year = attrs.get('exp_year', getattr(self.instance, 'exp_year', None))
        if year is not None and year < 100:
            year += 2000
            attrs['exp_year'] = year
        if (month is None) != (year is None):
            raise serializers.ValidationError({'exp_year': 'Укажите месяц и год вместе.'})
        if month and year:
            today = datetime.date.today()
            if (year, month) < (today.year, today.month):
                raise serializers.ValidationError({'exp_year': 'Срок действия карты истёк.'})
            if year > today.year + 20:
                raise serializers.ValidationError({'exp_year': 'Проверьте год.'})
        return attrs
