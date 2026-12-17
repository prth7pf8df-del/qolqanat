
from django.contrib.auth import get_user_model
from django.contrib.auth.password_validation import validate_password
from rest_framework import serializers
from .models import CustomerProfile, ProviderProfile

User = get_user_model()


class CustomerProfileSerializer(serializers.ModelSerializer):
    class Meta:
        model = CustomerProfile
        fields = ['default_address', 'city', 'notes']


class ProviderProfileSerializer(serializers.ModelSerializer):
    email = serializers.EmailField(source='user.email', read_only=True)
    phone = serializers.CharField(source='user.phone', read_only=True)
    avatar = serializers.ImageField(source='user.avatar', read_only=True)
    services = serializers.SerializerMethodField()

    class Meta:
        model = ProviderProfile
        fields = [
            'id', 'display_name', 'description', 'experience_years', 'city', 'address',
            'latitude', 'longitude', 'is_available', 'is_verified', 'rating_avg',
            'reviews_count', 'completed_orders_count', 'email', 'phone', 'avatar', 'services'
        ]
        read_only_fields = ['rating_avg', 'reviews_count', 'completed_orders_count', 'is_verified']

    def get_services(self, obj):
        from catalog.serializers import ProviderServiceSerializer
        return ProviderServiceSerializer(obj.services.select_related('service', 'service__category').all(), many=True).data


class ProviderProfileWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = ProviderProfile
        fields = [
            'display_name', 'description', 'experience_years', 'city', 'address',
            'latitude', 'longitude', 'is_available'
        ]


class UserSerializer(serializers.ModelSerializer):
    customer_profile = CustomerProfileSerializer(read_only=True)
    provider_profile = ProviderProfileSerializer(read_only=True)
    avatar = serializers.ImageField(required=False, allow_null=True)

    class Meta:
        model = User
        fields = [
            'id', 'email', 'username', 'first_name', 'last_name', 'phone', 'avatar',
            'active_role', 'is_customer', 'is_provider', 'customer_profile', 'provider_profile'
        ]
        read_only_fields = ['id', 'email', 'is_customer', 'is_provider']


class RegisterSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True, min_length=8)
    password_confirm = serializers.CharField(write_only=True)
    role = serializers.ChoiceField(choices=[('customer', 'customer'), ('provider', 'provider')], default='customer')

    class Meta:
        model = User
        fields = ['email', 'username', 'first_name', 'last_name', 'phone', 'password', 'password_confirm', 'role']

    def validate(self, attrs):
        if attrs['password'] != attrs['password_confirm']:
            raise serializers.ValidationError({'password_confirm': 'Пароли не совпадают.'})
        validate_password(attrs['password'])
        return attrs

    def create(self, validated_data):
        role = validated_data.pop('role', 'customer')
        validated_data.pop('password_confirm')
        password = validated_data.pop('password')
        email = validated_data.get('email')
        validated_data.setdefault('username', email.split('@')[0])
        # ensure unique username
        base_username = validated_data['username']
        counter = 1
        while User.objects.filter(username=validated_data['username']).exists():
            validated_data['username'] = f"{base_username}{counter}"
            counter += 1
        user = User(**validated_data)
        user.set_password(password)
        user.active_role = role
        user.is_customer = True if role == 'customer' else False
        user.is_provider = True if role == 'provider' else False
        # allow both later; at signup create selected one plus ensure customer profile exists
        if role == 'provider':
            user.is_provider = True
            user.is_customer = True  # single account can have both roles
        else:
            user.is_customer = True
        user.save()
        CustomerProfile.objects.get_or_create(user=user)
        if role == 'provider' or user.is_provider:
            ProviderProfile.objects.get_or_create(user=user, defaults={'display_name': f"{user.first_name} {user.last_name}".strip() or user.username})
        return user


class GoogleAuthSerializer(serializers.Serializer):
    id_token = serializers.CharField(write_only=True, max_length=8192, trim_whitespace=True)


class SwitchRoleSerializer(serializers.Serializer):
    role = serializers.ChoiceField(choices=['customer', 'provider'])
