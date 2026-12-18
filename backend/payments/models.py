from django.db import models
from django.conf import settings


class Payment(models.Model):
    METHOD_CARD_TEST = 'card_test'
    METHOD_CASH = 'cash'
    METHOD_EXTERNAL = 'external_checkout'
    METHOD_CHOICES = [
        (METHOD_CARD_TEST, 'Тестовая карта'),
        (METHOD_CASH, 'Наличными'),
        (METHOD_EXTERNAL, 'Онлайн-оплата (провайдер)'),
    ]
    STATUS_PENDING = 'pending'
    STATUS_PAID = 'paid'
    STATUS_FAILED = 'failed'
    STATUS_REFUNDED = 'refunded'
    STATUS_CHOICES = [
        (STATUS_PENDING, 'Ожидает'),
        (STATUS_PAID, 'Оплачено'),
        (STATUS_FAILED, 'Ошибка'),
        (STATUS_REFUNDED, 'Возврат'),
    ]

    order = models.OneToOneField('orders.Order', on_delete=models.CASCADE, related_name='payment')
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='payments')
    amount = models.DecimalField(max_digits=10, decimal_places=2)
    platform_fee = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    provider_amount = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    method = models.CharField(max_length=30, choices=METHOD_CHOICES, default=METHOD_CARD_TEST)
    provider = models.CharField(max_length=50, blank=True, default='test')
    provider_payment_id = models.CharField(max_length=120, blank=True, default='')
    idempotency_key = models.CharField(max_length=120, blank=True, default='', db_index=True)
    checkout_url = models.URLField(blank=True, default='')
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default=STATUS_PENDING)
    is_test = models.BooleanField(default=True)
    webhook_verified = models.BooleanField(default=False)
    raw_provider_payload = models.JSONField(default=dict, blank=True)
    note = models.CharField(max_length=255, blank=True, default='Тестовая оплата. Реальные средства не списываются.')
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ['-created_at']

    def __str__(self):
        return f"Payment #{self.id} order={self.order_id} {self.status}"


class PaymentEvent(models.Model):
    """Webhook/idempotency log."""
    provider = models.CharField(max_length=50)
    event_id = models.CharField(max_length=120)
    payment = models.ForeignKey(Payment, on_delete=models.CASCADE, related_name='events', null=True, blank=True)
    payload = models.JSONField(default=dict, blank=True)
    processed_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ('provider', 'event_id')
        ordering = ['-processed_at']
