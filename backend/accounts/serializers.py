
import re

from django.db import transaction
from django.contrib.auth import get_user_model
from django.contrib.auth.password_validation import validate_password
from rest_framework import serializers
from rest_framework_simplejwt.serializers import TokenObtainPairSerializer
from .models import CustomerProfile, ProviderProfile, ProviderPortfolioItem

User = get_user_model()


class CustomerProfileSerializer(serializers.ModelSerializer):
    class Meta:
        model = CustomerProfile
        fields = ['default_address', 'city', 'notes']


class ProviderProfileSerializer(serializers.ModelSerializer):
    phone = serializers.CharField(source='user.phone', read_only=True)
    avatar = serializers.ImageField(source='user.avatar', read_only=True)
    services = serializers.SerializerMethodField()
    portfolio = serializers.SerializerMethodField()
    distance_km = serializers.SerializerMethodField()

    class Meta:
        model = ProviderProfile
        fields = [
            'id', 'display_name', 'description', 'experience_years', 'city', 'address',
            'latitude', 'longitude', 'distance_km', 'is_available', 'is_verified', 'rating_avg',
            'reviews_count', 'completed_orders_count', 'phone', 'avatar', 'services', 'portfolio'
        ]
        read_only_fields = ['rating_avg', 'reviews_count', 'completed_orders_count', 'is_verified', 'distance_km']

    def get_services(self, obj):
        from catalog.serializers import ProviderServiceSerializer
        return ProviderServiceSerializer(
            obj.services.filter(
                is_active=True,
                service__is_active=True,
            ).select_related('service', 'service__category'),
            many=True,
        ).data

    def get_portfolio(self, obj):
        return ProviderPortfolioItemSerializer(
            obj.portfolio_items.all(), many=True, context=self.context,
        ).data

    def get_distance_km(self, obj):
        value = getattr(obj, 'distance_km', None)
        if value is None:
            return None
        return round(float(value), 2)


class ProviderPortfolioItemSerializer(serializers.ModelSerializer):
    class Meta:
        model = ProviderPortfolioItem
        fields = ['id', 'image', 'caption', 'created_at']
        read_only_fields = ['id', 'created_at']

    def validate_image(self, image):
        if image.size > 10 * 1024 * 1024:
            raise serializers.ValidationError('Размер фотографии не должен превышать 10 МБ.')
        return image


class ProviderProfileWriteSerializer(serializers.ModelSerializer):
    class Meta:
        model = ProviderProfile
        fields = [
            'display_name', 'description', 'experience_years', 'city', 'address',
            'latitude', 'longitude', 'is_available'
        ]


class UserSerializer(serializers.ModelSerializer):
    customer_profile = CustomerProfileSerializer(read_only=True)
    # False for Google-only accounts: they confirm deletion without a password.
    has_password = serializers.SerializerMethodField()

    def get_has_password(self, obj):
        return obj.has_usable_password()

    provider_profile = ProviderProfileSerializer(read_only=True)
    avatar = serializers.ImageField(required=False, allow_null=True)

    class Meta:
        model = User
        fields = [
            'id', 'email', 'username', 'first_name', 'last_name', 'phone', 'avatar',
            'active_role', 'is_customer', 'is_provider', 'customer_profile', 'provider_profile',
            'has_password',
        ]
        read_only_fields = ['id', 'email', 'is_customer', 'is_provider', 'has_password']


class RegisterSerializer(serializers.ModelSerializer):
    username = serializers.CharField(required=False, allow_blank=True, max_length=150)
    first_name = serializers.CharField(required=True, allow_blank=False, max_length=150)
    last_name = serializers.CharField(required=True, allow_blank=False, max_length=150)
    email = serializers.EmailField(required=True, validators=[])
    phone = serializers.CharField(required=True, allow_blank=False, max_length=30)
    password = serializers.CharField(write_only=True, min_length=8)
    password_confirm = serializers.CharField(write_only=True)
    role = serializers.ChoiceField(choices=[('customer', 'customer'), ('provider', 'provider')], default='customer')

    class Meta:
        model = User
        fields = ['email', 'username', 'first_name', 'last_name', 'phone', 'password', 'password_confirm', 'role']

    def validate(self, attrs):
        username = (attrs.get('username') or '').strip()
        if not username:
            username = attrs['email'].split('@', 1)[0]
        if User.objects.filter(username__iexact=username).exists():
            raise serializers.ValidationError({'username': 'Это имя пользователя уже занято.'})
        attrs['username'] = username
        attrs['first_name'] = attrs['first_name'].strip()
        attrs['last_name'] = attrs['last_name'].strip()
        if not attrs['first_name']:
            raise serializers.ValidationError({'first_name': 'Введите имя.'})
        if not attrs['last_name']:
            raise serializers.ValidationError({'last_name': 'Введите фамилию.'})
        if attrs['password'] != attrs['password_confirm']:
            raise serializers.ValidationError({'password_confirm': 'Пароли не совпадают.'})
        validate_password(attrs['password'])
        return attrs

    def validate_email(self, value):
        email = value.strip().lower()
        if User.objects.filter(email__iexact=email).exists():
            raise serializers.ValidationError('Аккаунт с таким email уже зарегистрирован.')
        return email

    def validate_phone(self, value):
        normalized = self._normalize_phone(value)
        existing_phones = User.objects.exclude(phone='').values_list('phone', flat=True)
        if any(self._try_normalize_phone(phone) == normalized for phone in existing_phones):
            raise serializers.ValidationError('Аккаунт с таким номером телефона уже зарегистрирован.')
        return normalized

    @staticmethod
    def _normalize_phone(value):
        raw = value.strip()
        digits = re.sub(r'\D', '', raw)
        if raw.startswith('00') and len(digits) > 2:
            digits = digits[2:]
            raw = '+' + digits
        elif len(digits) == 10:
            digits = '7' + digits
        elif len(digits) == 11 and digits.startswith('8'):
            digits = '7' + digits[1:]
        elif len(digits) == 11 and digits.startswith('7'):
            pass
        elif not raw.startswith('+'):
            raise serializers.ValidationError('Введите номер в международном формате, например +77001234567.')

        if not 8 <= len(digits) <= 15 or digits.startswith('0'):
            raise serializers.ValidationError('Введите корректный номер телефона.')
        return f'+{digits}'

    @classmethod
    def _try_normalize_phone(cls, value):
        try:
            return cls._normalize_phone(value)
        except serializers.ValidationError:
            return None

    @staticmethod
    def _available_username(email, requested_username):
        base = requested_username.strip() or email.split('@', 1)[0]
        base = re.sub(r'[^\w.@+-]', '_', base, flags=re.UNICODE).strip('_')[:140] or 'user'
        candidate = base
        suffix = 1
        while User.objects.filter(username=candidate).exists():
            candidate = f'{base[:140 - len(str(suffix))]}{suffix}'
            suffix += 1
        return candidate

    @transaction.atomic
    def create(self, validated_data):
        role = validated_data.pop('role', 'customer')
        validated_data.pop('password_confirm')
        password = validated_data.pop('password')
        email = validated_data['email']
        requested_username = validated_data.pop('username', '')
        username = self._available_username(email, requested_username)
        user = User.objects.create_user(
            username=username,
            password=password,
            active_role=role,
            is_customer=True,
            is_provider=(role == 'provider'),
            **validated_data,
        )
        CustomerProfile.objects.create(user=user)
        if role == 'provider':
            ProviderProfile.objects.create(
                user=user,
                display_name=f'{user.first_name} {user.last_name}'.strip(),
            )
        return user


class EmailTokenObtainPairSerializer(TokenObtainPairSerializer):
    default_error_messages = {
        **TokenObtainPairSerializer.default_error_messages,
        'no_active_account': 'Неверный email или пароль.',
    }


class GoogleAuthSerializer(serializers.Serializer):
    id_token = serializers.CharField(write_only=True, max_length=8192, trim_whitespace=True)


class SwitchRoleSerializer(serializers.Serializer):
    role = serializers.ChoiceField(choices=['customer', 'provider'])
