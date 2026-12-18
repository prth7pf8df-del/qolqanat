from rest_framework import viewsets, permissions
from rest_framework.exceptions import PermissionDenied
from rest_framework.decorators import action
from rest_framework.response import Response
from django.utils import timezone
from .models import Property, Equipment, MaintenanceRecord, MaintenanceReminder
from .serializers import PropertySerializer, EquipmentSerializer, MaintenanceRecordSerializer, MaintenanceReminderSerializer
from notifications.services import create_notification


class IsOwner(permissions.BasePermission):
    def has_object_permission(self, request, view, obj):
        owner = getattr(obj, 'user', None)
        if owner is not None:
            return owner.id == request.user.id
        prop = getattr(obj, 'property', None)
        return bool(prop and prop.user_id == request.user.id)


class PropertyViewSet(viewsets.ModelViewSet):
    serializer_class = PropertySerializer
    permission_classes = [permissions.IsAuthenticated, IsOwner]

    def get_queryset(self):
        return Property.objects.filter(user=self.request.user).prefetch_related('equipment', 'maintenance_records', 'reminders')

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)


class EquipmentViewSet(viewsets.ModelViewSet):
    serializer_class = EquipmentSerializer
    permission_classes = [permissions.IsAuthenticated, IsOwner]

    def get_queryset(self):
        return Equipment.objects.filter(property__user=self.request.user).select_related('property')

    def perform_create(self, serializer):
        prop = serializer.validated_data['property']
        if prop.user_id != self.request.user.id:
            raise PermissionDenied('Not your property')
        serializer.save()


class MaintenanceRecordViewSet(viewsets.ModelViewSet):
    serializer_class = MaintenanceRecordSerializer
    permission_classes = [permissions.IsAuthenticated, IsOwner]

    def get_queryset(self):
        return MaintenanceRecord.objects.filter(property__user=self.request.user).select_related('property', 'equipment', 'order')

    def perform_create(self, serializer):
        prop = serializer.validated_data['property']
        if prop.user_id != self.request.user.id:
            raise PermissionDenied('Not your property')
        serializer.save()


class MaintenanceReminderViewSet(viewsets.ModelViewSet):
    serializer_class = MaintenanceReminderSerializer
    permission_classes = [permissions.IsAuthenticated, IsOwner]

    def get_queryset(self):
        qs = MaintenanceReminder.objects.filter(property__user=self.request.user).select_related('property', 'equipment')
        status_param = self.request.query_params.get('status')
        if status_param:
            qs = qs.filter(status=status_param)
        return qs

    def perform_create(self, serializer):
        prop = serializer.validated_data['property']
        if prop.user_id != self.request.user.id:
            raise PermissionDenied('Not your property')
        serializer.save()

    @action(detail=False, methods=['post'], url_path='check-due')
    def check_due(self, request):
        today = timezone.localdate()
        due = self.get_queryset().filter(status=MaintenanceReminder.STATUS_PENDING, notify_sent=False, due_date__lte=today)
        count = 0
        for r in due:
            create_notification(request.user, 'Напоминание по дому', f'{r.title} ({r.property.name})', 'maintenance_reminder', {'reminder_id': r.id, 'property_id': r.property_id})
            r.notify_sent = True
            r.save(update_fields=['notify_sent'])
            count += 1
        return Response({'notified': count})
