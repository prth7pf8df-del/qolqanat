
from django.contrib import admin
from .models import Category, Service, ProviderService, Address

@admin.register(Category)
class CategoryAdmin(admin.ModelAdmin):
    list_display = ('name', 'slug', 'parent', 'order')
    list_filter = ('parent',)
    search_fields = ('name', 'slug')
    prepopulated_fields = {'slug': ('name',)}
    fieldsets = (
        (None, {'fields': ('name', 'slug', 'parent', 'icon', 'description', 'order')}),
        ('Локализация и изображения', {'fields': ('translations', 'image_asset', 'icon_asset')}),
    )

@admin.register(Service)
class ServiceAdmin(admin.ModelAdmin):
    list_display = ('name', 'category', 'pricing_type', 'base_price', 'is_active')
    list_filter = ('category', 'pricing_type', 'is_active')
    prepopulated_fields = {'slug': ('name',)}
    fieldsets = (
        (None, {'fields': ('name', 'slug', 'category', 'description', 'base_price', 'pricing_type', 'price_unit', 'is_active')}),
        ('Локализация и изображения', {'fields': ('translations', 'image_asset', 'icon_asset')}),
    )

@admin.register(ProviderService)
class ProviderServiceAdmin(admin.ModelAdmin):
    list_display = ('provider', 'service', 'pricing_type', 'price', 'experience_years', 'is_active', 'created_at')
    list_filter = ('pricing_type', 'is_active', 'service__category')
    search_fields = ('provider__display_name', 'service__name', 'description')


admin.site.register(Address)
