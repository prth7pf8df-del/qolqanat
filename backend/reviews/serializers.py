from django.db.models import Avg, Count
from rest_framework import serializers
from .models import Review
from orders.models import Order


class ReviewSerializer(serializers.ModelSerializer):
    customer_name = serializers.SerializerMethodField()
    provider_name = serializers.CharField(source='provider.display_name', read_only=True)

    class Meta:
        model = Review
        fields = ['id', 'order', 'customer', 'customer_name', 'provider', 'provider_name', 'rating', 'text', 'created_at']
        read_only_fields = ['id', 'customer', 'provider', 'created_at']

    def get_customer_name(self, obj):
        # Reviews are public: never fall back to the email address.
        first = (obj.customer.first_name or '').strip()
        last = (obj.customer.last_name or '').strip()
        if first and last:
            return f"{first} {last[0]}."
        return first or last or None

    def validate(self, attrs):
        request = self.context['request']
        order = attrs.get('order')
        if not order:
            return attrs
        if order.customer_id != request.user.id:
            raise serializers.ValidationError({'order': 'Вы можете оставить отзыв только к своему заказу.'})
        if order.status != Order.STATUS_COMPLETED:
            raise serializers.ValidationError({'order': 'Отзыв можно оставить только после завершения заказа.'})
        if hasattr(order, 'review'):
            raise serializers.ValidationError({'order': 'Отзыв для этого заказа уже существует.'})
        return attrs

    def create(self, validated_data):
        order = validated_data['order']
        validated_data['customer'] = self.context['request'].user
        validated_data['provider'] = order.provider
        review = super().create(validated_data)
        provider = review.provider
        agg = provider.reviews.aggregate(avg=Avg('rating'), count=Count('id'))
        provider.rating_avg = round(agg['avg'] or 0, 2)
        provider.reviews_count = agg['count'] or 0
        provider.save(update_fields=['rating_avg', 'reviews_count'])
        return review
