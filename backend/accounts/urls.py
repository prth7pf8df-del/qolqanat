
from django.urls import path
from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView
from .views import RegisterView, MeView, SwitchRoleView, MyProviderProfileView, ProviderPublicDetailView, GoogleAuthView

urlpatterns = [
    path('register/', RegisterView.as_view(), name='register'),
    path('google/', GoogleAuthView.as_view(), name='google_auth'),
    path('login/', TokenObtainPairView.as_view(), name='token_obtain_pair'),
    path('refresh/', TokenRefreshView.as_view(), name='token_refresh'),
    path('me/', MeView.as_view(), name='me'),
    path('switch-role/', SwitchRoleView.as_view(), name='switch_role'),
    path('provider-profile/me/', MyProviderProfileView.as_view(), name='my_provider_profile'),
    path('providers/<int:id>/', ProviderPublicDetailView.as_view(), name='provider_detail'),
]
