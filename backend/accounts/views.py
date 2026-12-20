
import logging
import re

from django.conf import settings
from django.contrib.auth import get_user_model
from django.db import IntegrityError, transaction
from rest_framework import generics, permissions, status, serializers
from rest_framework.exceptions import APIException
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework.parsers import MultiPartParser, FormParser, JSONParser
from rest_framework.throttling import ScopedRateThrottle
from rest_framework_simplejwt.tokens import RefreshToken
from rest_framework_simplejwt.exceptions import TokenError
from rest_framework_simplejwt.views import TokenObtainPairView

from .models import CustomerProfile, ProviderProfile, ProviderPortfolioItem
from .serializers import (
    RegisterSerializer, UserSerializer, SwitchRoleSerializer,
    CustomerProfileSerializer, ProviderProfileWriteSerializer, ProviderProfileSerializer,
    ProviderPortfolioItemSerializer, EmailTokenObtainPairSerializer,
    GoogleAuthSerializer,
)

User = get_user_model()
logger = logging.getLogger(__name__)


class GoogleAuthUnavailable(APIException):
    status_code = status.HTTP_503_SERVICE_UNAVAILABLE
    default_detail = 'Google sign-in is not configured.'


def _auth_payload(user, request):
    refresh = RefreshToken.for_user(user)
    return {
        'user': UserSerializer(user, context={'request': request}).data,
        'access': str(refresh.access_token),
        'refresh': str(refresh),
    }


class RegisterView(generics.CreateAPIView):
    queryset = User.objects.all()
    serializer_class = RegisterSerializer
    permission_classes = [permissions.AllowAny]
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = 'auth'

    def create(self, request, *args, **kwargs):
        try:
            with transaction.atomic():
                serializer = self.get_serializer(data=request.data)
                serializer.is_valid(raise_exception=True)
                user = serializer.save()
                payload = _auth_payload(user, request)
        except IntegrityError:
            return Response(
                {'email': ['Аккаунт с таким email уже зарегистрирован.']},
                status=status.HTTP_400_BAD_REQUEST,
            )
        except APIException:
            raise
        except Exception:
            logger.exception('Unexpected registration failure.')
            return Response(
                {'detail': 'Не удалось создать аккаунт. Попробуйте позже.'},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR,
            )
        return Response(payload, status=status.HTTP_201_CREATED)


class EmailTokenObtainPairView(TokenObtainPairView):
    serializer_class = EmailTokenObtainPairSerializer
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = 'auth'


def verify_google_id_token(raw_token):
    audience = getattr(settings, 'GOOGLE_OAUTH_CLIENT_ID', '')
    if not audience:
        raise GoogleAuthUnavailable()
    from google.auth.transport.requests import Request as GoogleRequest
    from google.oauth2 import id_token

    claims = id_token.verify_oauth2_token(
        raw_token,
        GoogleRequest(),
        audience=audience,
    )
    if claims.get('iss') not in ('accounts.google.com', 'https://accounts.google.com'):
        raise ValueError('Invalid Google token issuer.')
    if not claims.get('sub') or not claims.get('email'):
        raise ValueError('Required Google identity claims are missing.')
    if claims.get('email_verified') is not True:
        raise ValueError('Google email is not verified.')
    return claims


class GoogleAuthView(APIView):
    permission_classes = [permissions.AllowAny]
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = 'auth'

    def post(self, request):
        serializer = GoogleAuthSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        raw_token = serializer.validated_data['id_token']
        try:
            claims = verify_google_id_token(raw_token)
        except APIException:
            raise
        except Exception:
            return Response(
                {'detail': 'Google token is invalid or expired.'},
                status=status.HTTP_401_UNAUTHORIZED,
            )

        email = claims['email'].strip().lower()
        try:
            with transaction.atomic():
                user = User.objects.select_for_update().filter(google_sub=claims['sub']).first()
                if user is None:
                    # Never silently take over a password account on an email match.
                    if User.objects.filter(email__iexact=email).exists():
                        return Response(
                            {'code': 'account_link_required', 'detail': 'An account with this email already exists. Sign in with its current method, then link Google.'},
                            status=status.HTTP_409_CONFLICT,
                        )
                    full_name = str(claims.get('name') or '').strip()
                    given_name = str(claims.get('given_name') or '').strip()
                    family_name = str(claims.get('family_name') or '').strip()
                    if not given_name and full_name:
                        name_parts = full_name.split(maxsplit=1)
                        given_name = name_parts[0]
                        family_name = family_name or (name_parts[1] if len(name_parts) > 1 else '')
                    base = re.sub(r'[^\w.@+-]', '_', email.split('@', 1)[0])[:140] or 'google_user'
                    username = base
                    suffix = 1
                    while User.objects.filter(username=username).exists():
                        username = f'{base[:140 - len(str(suffix))]}{suffix}'
                        suffix += 1
                    user = User(
                        username=username,
                        email=email,
                        first_name=given_name[:150],
                        last_name=family_name[:150],
                        google_sub=claims['sub'],
                        active_role='customer',
                        is_customer=True,
                        is_provider=False,
                    )
                    user.set_unusable_password()
                    user.save()
                    CustomerProfile.objects.create(user=user)
                payload = _auth_payload(user, request)
        except IntegrityError:
            return Response(
                {'detail': 'An account already exists for this Google identity or email.'},
                status=status.HTTP_409_CONFLICT,
            )
        except Exception:
            logger.exception('Unexpected Google authentication failure.')
            return Response(
                {'detail': 'Google sign-in is temporarily unavailable.'},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR,
            )
        return Response(payload, status=status.HTTP_200_OK)


class LogoutView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        refresh_value = request.data.get('refresh')
        if not isinstance(refresh_value, str) or not refresh_value:
            raise serializers.ValidationError({'refresh': 'Refresh token is required.'})
        try:
            token = RefreshToken(refresh_value)
            if str(token.get('user_id')) != str(request.user.pk):
                raise serializers.ValidationError({'refresh': 'Invalid refresh token.'})
            token.blacklist()
        except TokenError:
            raise serializers.ValidationError({'refresh': 'Invalid refresh token.'})
        return Response(status=status.HTTP_204_NO_CONTENT)


class MeView(APIView):
    parser_classes = [MultiPartParser, FormParser, JSONParser]

    def get(self, request):
        return Response(UserSerializer(request.user, context={'request': request}).data)

    def patch(self, request):
        user = request.user
        allowed = ['first_name', 'last_name', 'phone', 'avatar', 'username']
        for field in allowed:
            if field in request.data:
                setattr(user, field, request.data[field])
        # handle avatar clear
        if request.data.get('avatar') == '' or request.data.get('avatar') is None and 'avatar' in request.data:
            pass
        user.save()
        # customer profile updates
        if hasattr(user, 'customer_profile'):
            cp = user.customer_profile
            for f in ['default_address', 'city', 'notes']:
                if f in request.data:
                    setattr(cp, f, request.data[f])
            cp.save()
        return Response(UserSerializer(user, context={'request': request}).data)

    def delete(self, request):
        """Delete the account.

        Personal data only the user owns is deleted. Orders, chats and
        reviews stay for the other party, but the account behind them is
        anonymised and can no longer sign in. Users with a password confirm
        with it; Google-only users send {"confirm": true}.
        """
        user = request.user
        if user.has_usable_password():
            if not user.check_password(str(request.data.get('password') or '')):
                raise serializers.ValidationError({'password': 'Неверный пароль.'})
        elif request.data.get('confirm') is not True:
            raise serializers.ValidationError({'confirm': 'Подтвердите удаление аккаунта.'})
        delete_account(user)
        return Response(status=status.HTTP_204_NO_CONTENT)


class SwitchRoleView(APIView):
    def post(self, request):
        serializer = SwitchRoleSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        role = serializer.validated_data['role']
        user = request.user
        if role == 'provider':
            ProviderProfile.objects.get_or_create(user=user, defaults={
                'display_name': f"{user.first_name} {user.last_name}".strip() or user.username
            })
            user.is_provider = True
        else:
            CustomerProfile.objects.get_or_create(user=user)
            user.is_customer = True
        user.active_role = role
        user.save()
        return Response(UserSerializer(user, context={'request': request}).data)


class MyProviderProfileView(APIView):
    parser_classes = [MultiPartParser, FormParser, JSONParser]

    def get(self, request):
        profile, _ = ProviderProfile.objects.get_or_create(user=request.user, defaults={
            'display_name': f"{request.user.first_name} {request.user.last_name}".strip() or request.user.username
        })
        return Response(ProviderProfileSerializer(profile, context={'request': request}).data)

    def patch(self, request):
        profile, _ = ProviderProfile.objects.get_or_create(user=request.user, defaults={
            'display_name': f"{request.user.first_name} {request.user.last_name}".strip() or request.user.username
        })
        serializer = ProviderProfileWriteSerializer(profile, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        serializer.save()
        # also allow updating user fields
        user = request.user
        for f in ['first_name', 'last_name', 'phone']:
            if f in request.data:
                setattr(user, f, request.data[f])
        user.is_provider = True
        if user.active_role != 'provider':
            # don't force switch, but ensure role exists
            pass
        user.save()
        return Response(ProviderProfileSerializer(profile, context={'request': request}).data)


class ProviderPublicDetailView(generics.RetrieveAPIView):
    queryset = ProviderProfile.objects.filter(user__is_provider=True).select_related('user').prefetch_related('services__service__category')
    serializer_class = ProviderProfileSerializer
    permission_classes = [permissions.AllowAny]
    lookup_field = 'id'


class IsProviderAccount(permissions.BasePermission):
    def has_permission(self, request, view):
        return bool(request.user and request.user.is_authenticated and request.user.is_provider)


class MyProviderPortfolioListCreateView(generics.ListCreateAPIView):
    serializer_class = ProviderPortfolioItemSerializer
    permission_classes = [permissions.IsAuthenticated, IsProviderAccount]
    parser_classes = [MultiPartParser, FormParser, JSONParser]

    def get_queryset(self):
        if not self.request.user.is_provider:
            return ProviderPortfolioItem.objects.none()
        return ProviderPortfolioItem.objects.filter(provider__user=self.request.user)

    def perform_create(self, serializer):
        if not self.request.user.is_provider:
            from rest_framework.exceptions import PermissionDenied
            raise PermissionDenied('Сначала активируйте режим специалиста.')
        profile, _ = ProviderProfile.objects.get_or_create(
            user=self.request.user,
            defaults={'display_name': self.request.user.username},
        )
        if profile.portfolio_items.count() >= 12:
            from rest_framework.exceptions import ValidationError
            raise ValidationError({'image': 'В портфолио можно добавить не более 12 фотографий.'})
        serializer.save(provider=profile)


class MyProviderPortfolioItemView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = ProviderPortfolioItemSerializer
    permission_classes = [permissions.IsAuthenticated, IsProviderAccount]
    parser_classes = [MultiPartParser, FormParser, JSONParser]

    def get_queryset(self):
        if not self.request.user.is_provider:
            return ProviderPortfolioItem.objects.none()
        return ProviderPortfolioItem.objects.filter(provider__user=self.request.user)


@transaction.atomic
def delete_account(user):
    from rest_framework_simplejwt.token_blacklist.models import BlacklistedToken, OutstandingToken
    from catalog.models import ProviderService

    # Data that belongs only to this user.
    for rel in ('addresses', 'device_tokens', 'notifications', 'properties',
                'assistant_conversations', 'problem_analyses', 'price_estimates',
                'saved_cards'):
        manager = getattr(user, rel, None)
        if manager is not None:
            manager.all().delete()
    profile = getattr(user, 'provider_profile', None)
    if profile is not None:
        ProviderService.objects.filter(provider=profile).update(is_active=False)
        for item in profile.portfolio_items.all():
            if getattr(item, 'image', None):
                item.image.delete(save=False)
            item.delete()
        profile.display_name = 'Удалённый специалист'
        profile.description = ''
        profile.address = ''
        profile.latitude = None
        profile.longitude = None
        profile.is_available = False
        profile.save()
    customer = getattr(user, 'customer_profile', None)
    if customer is not None:
        customer.default_address = ''
        customer.notes = ''
        customer.save()

    # Sign out everywhere.
    for token in OutstandingToken.objects.filter(user=user):
        BlacklistedToken.objects.get_or_create(token=token)

    # Keep the row for orders and chats, but nothing that identifies the person.
    if user.avatar:
        user.avatar.delete(save=False)
    user.email = f'deleted-{user.pk}@deleted.qolqanat.invalid'
    user.username = f'deleted-{user.pk}'
    user.first_name = 'Удалённый'
    user.last_name = 'пользователь'
    user.phone = ''
    user.avatar = None
    user.google_sub = None  # signing in with Google again starts a new account
    user.is_provider = False
    user.is_active = False
    user.set_unusable_password()
    user.save()
