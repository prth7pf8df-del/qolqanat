from django.contrib import admin
from .models import Property, Equipment, MaintenanceRecord, MaintenanceReminder

admin.site.register(Property)
admin.site.register(Equipment)
admin.site.register(MaintenanceRecord)
admin.site.register(MaintenanceReminder)
