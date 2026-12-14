
from django.contrib import admin
from .models import Order, OrderPhoto, OrderStatusHistory

class OrderPhotoInline(admin.TabularInline):
    model = OrderPhoto
    extra = 0

class OrderStatusHistoryInline(admin.TabularInline):
    model = OrderStatusHistory
    extra = 0
    readonly_fields = ('old_status','new_status','changed_by','note','created_at')

@admin.register(Order)
class OrderAdmin(admin.ModelAdmin):
    list_display = ('id','customer','provider','service','status','price','created_at')
    list_filter = ('status','created_at')
    search_fields = ('customer__email','provider__display_name','service__name')
    inlines = [OrderPhotoInline, OrderStatusHistoryInline]
