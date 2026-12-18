
from django.db import models
from django.contrib.auth.models import AbstractUser


class User(AbstractUser):
    ROLE_CUSTOMER = 'customer'
    ROLE_PROVIDER = 'provider'
    ROLE_CHOICES = [(ROLE_CUSTOMER, 'Customer'), (ROLE_PROVIDER, 'Provider')]

    email = models.EmailField(unique=True)
    google_sub = models.CharField(max_length=255, unique=True, blank=True, null=True, default=None)
    phone = models.CharField(max_length=30, blank=True)
    avatar = models.ImageField(upload_to='avatars/', blank=True, null=True)
    active_role = models.CharField(max_length=20, choices=ROLE_CHOICES, default=ROLE_CUSTOMER)
    is_customer = models.BooleanField(default=True)
    is_provider = models.BooleanField(default=False)

    USERNAME_FIELD = 'email'
    REQUIRED_FIELDS = ['username']

    def __str__(self):
        return self.email


class CustomerProfile(models.Model):
    user = models.OneToOneField(User, on_delete=models.CASCADE, related_name='customer_profile')
    default_address = models.CharField(max_length=255, blank=True)
    city = models.CharField(max_length=100, blank=True, default='Кызылорда')
    notes = models.TextField(blank=True)

    def __str__(self):
        return f"CustomerProfile({self.user.email})"


class ProviderProfile(models.Model):
    user = models.OneToOneField(User, on_delete=models.CASCADE, related_name='provider_profile')
    display_name = models.CharField(max_length=150, blank=True)
    description = models.TextField(blank=True)
    experience_years = models.PositiveIntegerField(default=0)
    city = models.CharField(max_length=100, blank=True, default='Кызылорда')
    address = models.CharField(max_length=255, blank=True)
    latitude = models.FloatField(null=True, blank=True)
    longitude = models.FloatField(null=True, blank=True)
    is_available = models.BooleanField(default=True)
    is_verified = models.BooleanField(default=False)
    rating_avg = models.DecimalField(max_digits=3, decimal_places=2, default=0)
    reviews_count = models.PositiveIntegerField(default=0)
    completed_orders_count = models.PositiveIntegerField(default=0)

    def __str__(self):
        return self.display_name or self.user.email


class ProviderPortfolioItem(models.Model):
    provider = models.ForeignKey(
        ProviderProfile, on_delete=models.CASCADE, related_name='portfolio_items',
    )
    image = models.ImageField(upload_to='provider_portfolio/')
    caption = models.CharField(max_length=240, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-created_at', '-id']
