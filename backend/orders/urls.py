
from django.urls import path
from .views import (
    CustomerOrderListCreateView, CustomerOrderDetailView,
    ProviderOrderListView, ProviderIncomingOrdersView, OrderStatusUpdateView
)

urlpatterns = [
    path('orders/', CustomerOrderListCreateView.as_view(), name='order-list-create'),
    path('orders/<int:pk>/', CustomerOrderDetailView.as_view(), name='order-detail'),
    path('orders/<int:pk>/status/', OrderStatusUpdateView.as_view(), name='order-status'),
    path('provider/orders/', ProviderOrderListView.as_view(), name='provider-orders'),
    path('provider/orders/incoming/', ProviderIncomingOrdersView.as_view(), name='provider-incoming-orders'),
]
