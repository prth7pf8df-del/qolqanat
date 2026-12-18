
from django.urls import path
from rest_framework_simplejwt.views import TokenRefreshView
from .views import RegisterView, MeView, SwitchRoleView, MyProviderProfileView, MyProviderPortfolioListCreateView, MyProviderPortfolioItemView, ProviderPublicDetailView, EmailTokenObtainPairView, LogoutView, GoogleAuthView

urlpatterns = [
    path('register/', RegisterView.as_view(), name='register'),
    path('login/', EmailTokenObtainPairView.as_view(), name='token_obtain_pair'),
    path('google/', GoogleAuthView.as_view(), name='google_auth'),
    path('refresh/', TokenRefreshView.as_view(), name='token_refresh'),
    path('logout/', LogoutView.as_view(), name='logout'),
    path('me/', MeView.as_view(), name='me'),
    path('switch-role/', SwitchRoleView.as_view(), name='switch_role'),
    path('provider-profile/me/', MyProviderProfileView.as_view(), name='my_provider_profile'),
    path('provider-profile/me/portfolio/', MyProviderPortfolioListCreateView.as_view(), name='my_provider_portfolio'),
    path('provider-profile/me/portfolio/<int:pk>/', MyProviderPortfolioItemView.as_view(), name='my_provider_portfolio_item'),
    path('providers/<int:id>/', ProviderPublicDetailView.as_view(), name='provider_detail'),
]
