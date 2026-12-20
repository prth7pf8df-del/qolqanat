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
    card = models.ForeignKey('payments.SavedCard', on_delete=models.SET_NULL, null=True, blank=True, related_name='payments')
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


class SavedCard(models.Model):
    """A customer's saved card, as a payment provider keeps it.

    The full card number and CVV never reach this server: a real provider
    tokenises the card on its own secure form and returns a token, and the
    test provider keeps only what is printed on a receipt (bank, brand, last
    four digits, expiry if given). `token` is the provider's handle for
    charging the card.
    """
    BANK_CHOICES = [
        ('kaspi', 'Kaspi Bank'),
        ('halyk', 'Halyk Bank'),
        ('freedom', 'Freedom Bank'),
        ('jusan', 'Jusan Bank'),
        ('forte', 'ForteBank'),
        ('bcc', 'Bank CenterCredit'),
        ('homecredit', 'Home Credit Bank'),
        ('bereke', 'Bereke Bank'),
        ('eurasian', 'Eurasian Bank'),
        ('otbasy', 'Otbasy Bank'),
        ('rbk', 'Bank RBK'),
        ('altyn', 'Altyn Bank'),
        ('other', 'Другой банк'),
    ]
    BRAND_CHOICES = [
        ('visa', 'Visa'),
        ('mastercard', 'Mastercard'),
        ('mir', 'Мир'),
        ('unionpay', 'UnionPay'),
        ('other', 'Другая'),
    ]

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='saved_cards')
    provider = models.CharField(max_length=50, default='test')
    token = models.CharField(max_length=200, blank=True, default='')
    bank = models.CharField(max_length=20, choices=BANK_CHOICES, blank=True, default='')
    brand = models.CharField(max_length=20, choices=BRAND_CHOICES, default='other')
    last4 = models.CharField(max_length=4)
    exp_month = models.PositiveSmallIntegerField(null=True, blank=True)
    exp_year = models.PositiveSmallIntegerField(null=True, blank=True)
    is_default = models.BooleanField(default=False)
    is_test = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-is_default', '-created_at']

    def __str__(self):
        return f"{self.get_brand_display()} •••• {self.last4}"
