from django.urls import path
from .views import SavedCardDetailView, SavedCardListCreateView, PaymentListView, PaymentCreateView, PaymentPayView, PaymentStatusView, PaymentWebhookView

urlpatterns = [
    path('payments/cards/', SavedCardListCreateView.as_view(), name='saved-card-list'),
    path('payments/cards/<int:pk>/', SavedCardDetailView.as_view(), name='saved-card-detail'),
    path('payments/', PaymentListView.as_view(), name='payment-list'),
    path('payments/create/', PaymentCreateView.as_view(), name='payment-create'),
    path('payments/<int:pk>/pay/', PaymentPayView.as_view(), name='payment-pay'),
    path('payments/<int:pk>/status/', PaymentStatusView.as_view(), name='payment-status'),
    path('payments/webhook/', PaymentWebhookView.as_view(), name='payment-webhook'),
]
