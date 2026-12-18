from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import PropertyViewSet, EquipmentViewSet, MaintenanceRecordViewSet, MaintenanceReminderViewSet

router = DefaultRouter()
router.register('properties', PropertyViewSet, basename='property')
router.register('equipment', EquipmentViewSet, basename='equipment')
router.register('maintenance-records', MaintenanceRecordViewSet, basename='maintenance-record')
router.register('reminders', MaintenanceReminderViewSet, basename='reminder')

urlpatterns = [
    path('', include(router.urls)),
]
