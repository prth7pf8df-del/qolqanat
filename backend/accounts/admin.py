
from django.contrib import admin
from django.contrib.auth.admin import UserAdmin as BaseUserAdmin
from .models import User, CustomerProfile, ProviderProfile

@admin.register(User)
class UserAdmin(BaseUserAdmin):
    list_display = ('email', 'username', 'first_name', 'last_name', 'active_role', 'is_staff')
    search_fields = ('email', 'username', 'phone', 'first_name', 'last_name')
    fieldsets = BaseUserAdmin.fieldsets + (
        ('Qolqanat', {'fields': ('phone', 'avatar', 'active_role', 'is_customer', 'is_provider')}),
    )

admin.site.register(CustomerProfile)
admin.site.register(ProviderProfile)
