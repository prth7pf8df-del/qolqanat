from django.db import models
from django.conf import settings


class Payment(models.Model):
    METHOD_CARD_TEST = 'card_test'
    METHOD_CASH = 'cash'
    METHOD_CHOICES = [
        (METHOD_CARD_TEST, 'Тестовая карта'),
        (METHOD_CASH, 'Наличными'),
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
    method = models.CharField(max_length=30, choices=METHOD_CHOICES, default=METHOD_CARD_TEST)
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default=STATUS_PENDING)
    is_test = models.BooleanField(default=True)
    note = models.CharField(max_length=255, blank=True, default='Тестовая оплата. Реальные средства не списываются.')
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ['-created_at']

    def __str__(self):
        return f"Payment #{self.id} order={self.order_id} {self.status}"
