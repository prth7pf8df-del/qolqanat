
from django.db import models
from django.conf import settings


class Order(models.Model):
    STATUS_PENDING = 'pending'
    STATUS_ACCEPTED = 'accepted'
    STATUS_IN_PROGRESS = 'in_progress'
    STATUS_COMPLETED = 'completed'
    STATUS_CANCELLED = 'cancelled'
    STATUS_CHOICES = [
        (STATUS_PENDING, 'Ожидает'),
        (STATUS_ACCEPTED, 'Принят'),
        (STATUS_IN_PROGRESS, 'В работе'),
        (STATUS_COMPLETED, 'Завершён'),
        (STATUS_CANCELLED, 'Отменён'),
    ]

    customer = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='customer_orders')
    provider = models.ForeignKey('accounts.ProviderProfile', on_delete=models.PROTECT, related_name='orders')
    service = models.ForeignKey('catalog.Service', on_delete=models.PROTECT, related_name='orders')
    provider_service = models.ForeignKey(
        'catalog.ProviderService', null=True, blank=True, on_delete=models.SET_NULL,
        related_name='orders',
    )
    address = models.ForeignKey('catalog.Address', on_delete=models.SET_NULL, null=True, blank=True, related_name='orders')
    address_text = models.CharField(max_length=355, blank=True)
    description = models.TextField(blank=True)
    scheduled_date = models.DateField(null=True, blank=True)
    scheduled_time = models.TimeField(null=True, blank=True)
    price = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default=STATUS_PENDING)
    cancel_reason = models.TextField(blank=True)
    ai_analysis = models.ForeignKey('ai_assistant.ProblemAnalysis', on_delete=models.SET_NULL, null=True, blank=True, related_name='orders')
    property = models.ForeignKey('home.Property', on_delete=models.SET_NULL, null=True, blank=True, related_name='orders')
    equipment = models.ForeignKey('home.Equipment', on_delete=models.SET_NULL, null=True, blank=True, related_name='orders')
    is_emergency = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['status', 'created_at']),
            models.Index(fields=['customer', 'created_at']),
            models.Index(fields=['provider', 'created_at']),
        ]

    def __str__(self):
        return f"Order #{self.id} ({self.status})"


class OrderPhoto(models.Model):
    order = models.ForeignKey(Order, on_delete=models.CASCADE, related_name='photos')
    image = models.ImageField(upload_to='order_photos/')
    uploaded_at = models.DateTimeField(auto_now_add=True)


class OrderStatusHistory(models.Model):
    order = models.ForeignKey(Order, on_delete=models.CASCADE, related_name='status_history')
    old_status = models.CharField(max_length=20, blank=True)
    new_status = models.CharField(max_length=20)
    changed_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True)
    note = models.TextField(blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['created_at']
