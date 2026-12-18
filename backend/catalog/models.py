
from django.db import models
from django.conf import settings
from django.core.exceptions import ValidationError
from django.utils import timezone


class Category(models.Model):
    name = models.CharField(max_length=120)
    slug = models.SlugField(unique=True)
    parent = models.ForeignKey(
        'self', null=True, blank=True, on_delete=models.PROTECT,
        related_name='children',
    )
    icon = models.CharField(max_length=50, blank=True, default='home_repair_service')
    description = models.TextField(blank=True)
    order = models.PositiveIntegerField(default=0)
    # Translations and asset paths are additive metadata; existing names and
    # foreign keys remain the backwards-compatible catalogue identifiers.
    translations = models.JSONField(default=dict, blank=True)
    image_asset = models.CharField(max_length=255, blank=True, default='')
    icon_asset = models.CharField(max_length=255, blank=True, default='')

    class Meta:
        ordering = ['order', 'name']
        verbose_name_plural = 'Categories'

    def __str__(self):
        return self.name


class Service(models.Model):
    PRICE_FIXED = 'fixed'
    PRICE_ON_REQUEST = 'on_request'
    PRICE_TYPE_CHOICES = [
        (PRICE_FIXED, 'Фиксированная цена'),
        (PRICE_ON_REQUEST, 'Стоимость уточняется'),
    ]

    category = models.ForeignKey(Category, on_delete=models.CASCADE, related_name='services')
    name = models.CharField(max_length=150)
    slug = models.SlugField()
    description = models.TextField(blank=True)
    base_price = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    pricing_type = models.CharField(
        max_length=20, choices=PRICE_TYPE_CHOICES, default=PRICE_ON_REQUEST,
    )
    price_unit = models.CharField(max_length=50, default='за услугу')
    is_active = models.BooleanField(default=True)
    translations = models.JSONField(default=dict, blank=True)
    image_asset = models.CharField(max_length=255, blank=True, default='')
    icon_asset = models.CharField(max_length=255, blank=True, default='')

    class Meta:
        ordering = ['name']
        unique_together = ('category', 'slug')

    def __str__(self):
        return f"{self.category.name} / {self.name}"


class ProviderService(models.Model):
    PRICE_FIXED = 'fixed'
    PRICE_ON_REQUEST = 'on_request'
    PRICE_TYPE_CHOICES = [
        (PRICE_FIXED, 'Фиксированная цена'),
        (PRICE_ON_REQUEST, 'Цена договорная'),
    ]

    provider = models.ForeignKey('accounts.ProviderProfile', on_delete=models.CASCADE, related_name='services')
    service = models.ForeignKey(Service, on_delete=models.CASCADE, related_name='provider_services')
    price = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    pricing_type = models.CharField(max_length=20, choices=PRICE_TYPE_CHOICES, default=PRICE_FIXED)
    price_unit = models.CharField(max_length=50, default='за услугу')
    description = models.TextField(blank=True)
    experience_years = models.PositiveSmallIntegerField(null=True, blank=True)
    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(default=timezone.now, editable=False)

    class Meta:
        unique_together = ('provider', 'service')

    def clean(self):
        super().clean()
        if self.pricing_type == self.PRICE_FIXED and self.price <= 0:
            raise ValidationError({'price': 'Для фиксированной цены укажите положительную сумму.'})
        if self.pricing_type == self.PRICE_ON_REQUEST and self.price != 0:
            raise ValidationError({'price': 'Для договорной цены сумма должна быть нулевой.'})

    def __str__(self):
        return f"{self.provider} - {self.service.name}"


class Address(models.Model):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='addresses')
    label = models.CharField(max_length=100, default='Дом')
    city = models.CharField(max_length=100, default='Кызылорда')
    street = models.CharField(max_length=255)
    apartment = models.CharField(max_length=50, blank=True)
    entrance = models.CharField(max_length=50, blank=True)
    floor = models.CharField(max_length=50, blank=True)
    comment = models.TextField(blank=True)
    latitude = models.FloatField(null=True, blank=True)
    longitude = models.FloatField(null=True, blank=True)
    is_default = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-is_default', '-created_at']

    def __str__(self):
        return f"{self.city}, {self.street}"

    def save(self, *args, **kwargs):
        super().save(*args, **kwargs)
        if self.is_default:
            Address.objects.filter(user=self.user, is_default=True).exclude(pk=self.pk).update(is_default=False)
