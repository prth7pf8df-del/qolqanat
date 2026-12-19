from django.contrib import admin
from .models import Review, ReviewPhoto


class ReviewPhotoInline(admin.TabularInline):
    model = ReviewPhoto
    extra = 0


@admin.register(Review)
class ReviewAdmin(admin.ModelAdmin):
    list_display = ['id', 'provider', 'customer', 'rating', 'created_at']
    inlines = [ReviewPhotoInline]
