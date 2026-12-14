from django.urls import path
from .views import PaymentListView, PaymentCreateView, PaymentPayView

urlpatterns = [
    path('payments/', PaymentListView.as_view(), name='payment-list'),
    path('payments/create/', PaymentCreateView.as_view(), name='payment-create'),
    path('payments/<int:pk>/pay/', PaymentPayView.as_view(), name='payment-pay'),
]
