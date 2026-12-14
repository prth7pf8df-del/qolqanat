
from django.contrib.auth import get_user_model
from rest_framework import generics, permissions, status
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework.parsers import MultiPartParser, FormParser, JSONParser
from rest_framework_simplejwt.tokens import RefreshToken

from .models import CustomerProfile, ProviderProfile
from .serializers import (
    RegisterSerializer, UserSerializer, SwitchRoleSerializer,
    CustomerProfileSerializer, ProviderProfileWriteSerializer, ProviderProfileSerializer
)

User = get_user_model()


class RegisterView(generics.CreateAPIView):
    queryset = User.objects.all()
    serializer_class = RegisterSerializer
    permission_classes = [permissions.AllowAny]

    def create(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = serializer.save()
        refresh = RefreshToken.for_user(user)
        return Response({
            'user': UserSerializer(user, context={'request': request}).data,
            'access': str(refresh.access_token),
            'refresh': str(refresh),
        }, status=status.HTTP_201_CREATED)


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
    queryset = ProviderProfile.objects.select_related('user').prefetch_related('services__service__category')
    serializer_class = ProviderProfileSerializer
    permission_classes = [permissions.AllowAny]
    lookup_field = 'id'
