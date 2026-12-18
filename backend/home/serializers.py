from rest_framework import serializers
from .models import Property, Equipment, MaintenanceRecord, MaintenanceReminder


class EquipmentSerializer(serializers.ModelSerializer):
    class Meta:
        model = Equipment
        fields = ['id','property','name','brand','model','purchase_date','installation_date','warranty_until','maintenance_interval_months','notes','photo','created_at']
        read_only_fields = ['id','created_at']


class MaintenanceRecordSerializer(serializers.ModelSerializer):
    class Meta:
        model = MaintenanceRecord
        fields = ['id','property','equipment','order','service_category','title','description','performed_at','cost','created_at']
        read_only_fields = ['id','created_at']


class MaintenanceReminderSerializer(serializers.ModelSerializer):
    property_name = serializers.CharField(source='property.name', read_only=True)
    equipment_name = serializers.CharField(source='equipment.name', read_only=True, default='')

    class Meta:
        model = MaintenanceReminder
        fields = ['id','property','property_name','equipment','equipment_name','title','description','due_date','status','notify_sent','created_at']
        read_only_fields = ['id','notify_sent','created_at']


class PropertySerializer(serializers.ModelSerializer):
    equipment = EquipmentSerializer(many=True, read_only=True)
    maintenance_records = MaintenanceRecordSerializer(many=True, read_only=True)
    reminders = MaintenanceReminderSerializer(many=True, read_only=True)

    class Meta:
        model = Property
        fields = ['id','name','address','property_type','area_sqm','rooms','construction_year','description','photo','created_at','equipment','maintenance_records','reminders']
        read_only_fields = ['id','created_at']
