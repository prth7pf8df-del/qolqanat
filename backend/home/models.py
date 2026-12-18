from django.db import models
from django.conf import settings


class Property(models.Model):
    TYPE_CHOICES = [
        ('apartment', 'Квартира'),
        ('house', 'Дом'),
        ('office', 'Офис'),
        ('other', 'Другое'),
    ]
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='properties')
    name = models.CharField(max_length=150)
    address = models.CharField(max_length=255, blank=True)
    property_type = models.CharField(max_length=30, choices=TYPE_CHOICES, default='apartment')
    area_sqm = models.FloatField(null=True, blank=True)
    rooms = models.PositiveSmallIntegerField(null=True, blank=True)
    construction_year = models.PositiveSmallIntegerField(null=True, blank=True)
    description = models.TextField(blank=True)
    photo = models.ImageField(upload_to='properties/', null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-created_at']

    def __str__(self):
        return f"{self.name} ({self.user_id})"


class Equipment(models.Model):
    property = models.ForeignKey(Property, on_delete=models.CASCADE, related_name='equipment')
    name = models.CharField(max_length=150)
    brand = models.CharField(max_length=100, blank=True)
    model = models.CharField(max_length=100, blank=True)
    purchase_date = models.DateField(null=True, blank=True)
    installation_date = models.DateField(null=True, blank=True)
    warranty_until = models.DateField(null=True, blank=True)
    maintenance_interval_months = models.PositiveSmallIntegerField(null=True, blank=True)
    notes = models.TextField(blank=True)
    photo = models.ImageField(upload_to='equipment/', null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-created_at']

    def __str__(self):
        return self.name


class MaintenanceRecord(models.Model):
    property = models.ForeignKey(Property, on_delete=models.CASCADE, related_name='maintenance_records')
    equipment = models.ForeignKey(Equipment, on_delete=models.SET_NULL, null=True, blank=True, related_name='maintenance_records')
    order = models.ForeignKey('orders.Order', on_delete=models.SET_NULL, null=True, blank=True, related_name='maintenance_records')
    service_category = models.CharField(max_length=120, blank=True)
    title = models.CharField(max_length=200)
    description = models.TextField(blank=True)
    performed_at = models.DateField(null=True, blank=True)
    cost = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-performed_at', '-created_at']

    def __str__(self):
        return self.title


class MaintenanceReminder(models.Model):
    STATUS_PENDING = 'pending'
    STATUS_DONE = 'done'
    STATUS_CHOICES = [(STATUS_PENDING, 'Pending'), (STATUS_DONE, 'Done')]

    property = models.ForeignKey(Property, on_delete=models.CASCADE, related_name='reminders')
    equipment = models.ForeignKey(Equipment, on_delete=models.SET_NULL, null=True, blank=True, related_name='reminders')
    title = models.CharField(max_length=200)
    description = models.TextField(blank=True)
    due_date = models.DateField()
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default=STATUS_PENDING)
    notify_sent = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['due_date', '-created_at']

    def __str__(self):
        return self.title
