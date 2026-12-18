
from django.db import transaction
from django.utils import timezone
from django.shortcuts import get_object_or_404
from rest_framework import generics, permissions, status
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework.parsers import MultiPartParser, FormParser, JSONParser

from .models import Order, OrderPhoto, OrderStatusHistory
from .serializers import OrderSerializer, OrderCreateSerializer, OrderStatusUpdateSerializer
from accounts.models import ProviderProfile
from notifications.services import create_notification


ALLOWED_TRANSITIONS = {
    Order.STATUS_PENDING: {Order.STATUS_ACCEPTED, Order.STATUS_CANCELLED},
    Order.STATUS_ACCEPTED: {Order.STATUS_IN_PROGRESS, Order.STATUS_CANCELLED},
    Order.STATUS_IN_PROGRESS: {Order.STATUS_COMPLETED, Order.STATUS_CANCELLED},
    Order.STATUS_COMPLETED: set(),
    Order.STATUS_CANCELLED: set(),
}


class IsOwnerOrProvider(permissions.BasePermission):
    def has_object_permission(self, request, view, obj):
        if obj.customer_id == request.user.id:
            return True
        provider_profile = getattr(request.user, 'provider_profile', None)
        return provider_profile and obj.provider_id == provider_profile.id


class CustomerOrderListCreateView(generics.ListCreateAPIView):
    permission_classes = [permissions.IsAuthenticated]
    parser_classes = [MultiPartParser, FormParser, JSONParser]

    def get_queryset(self):
        qs = Order.objects.filter(customer=self.request.user).select_related(
            'service', 'service__category', 'provider', 'provider__user', 'address', 'customer'
        ).prefetch_related('photos', 'status_history')
        status_param = self.request.query_params.get('status')
        if status_param:
            qs = qs.filter(status=status_param)
        return qs

    def get_serializer_class(self):
        if self.request.method == 'POST':
            return OrderCreateSerializer
        return OrderSerializer

    def create(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        order = serializer.save()
        # handle uploaded photos
        files = request.FILES.getlist('photos')
        for f in files[:10]:
            OrderPhoto.objects.create(order=order, image=f)
        return Response(OrderSerializer(order, context={'request': request}).data, status=status.HTTP_201_CREATED)


class CustomerOrderDetailView(generics.RetrieveAPIView):
    serializer_class = OrderSerializer
    permission_classes = [permissions.IsAuthenticated, IsOwnerOrProvider]

    def get_queryset(self):
        return Order.objects.select_related('service', 'service__category', 'provider', 'provider__user', 'address', 'customer').prefetch_related('photos', 'status_history')


class ProviderOrderListView(generics.ListAPIView):
    serializer_class = OrderSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        profile = getattr(self.request.user, 'provider_profile', None)
        if not profile:
            return Order.objects.none()
        qs = Order.objects.filter(provider=profile).select_related(
            'service', 'service__category', 'provider', 'provider__user', 'address', 'customer'
        ).prefetch_related('photos', 'status_history')
        status_param = self.request.query_params.get('status')
        if status_param:
            qs = qs.filter(status=status_param)
        return qs


class ProviderIncomingOrdersView(generics.ListAPIView):
    serializer_class = OrderSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        profile = getattr(self.request.user, 'provider_profile', None)
        if not profile:
            return Order.objects.none()
        return Order.objects.filter(provider=profile, status=Order.STATUS_PENDING).select_related(
            'service', 'service__category', 'provider', 'provider__user', 'address', 'customer'
        ).prefetch_related('photos', 'status_history')


class OrderStatusUpdateView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, pk):
        serializer = OrderStatusUpdateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        new_status = serializer.validated_data['status']
        note = serializer.validated_data.get('note', '')

        with transaction.atomic():
            order = get_object_or_404(Order.objects.select_for_update(), pk=pk)
            user = request.user
            provider_profile = getattr(user, 'provider_profile', None)

            is_customer = order.customer_id == user.id
            is_provider = provider_profile and order.provider_id == provider_profile.id
            if not (is_customer or is_provider):
                return Response({'detail': 'Нет доступа.'}, status=status.HTTP_403_FORBIDDEN)

            # Role-based transition rules
            if new_status == Order.STATUS_ACCEPTED:
                if not is_provider:
                    return Response({'detail': 'Только специалист может принять заказ.'}, status=status.HTTP_403_FORBIDDEN)
                if order.status != Order.STATUS_PENDING:
                    return Response({'detail': 'Заказ уже обработан.'}, status=status.HTTP_409_CONFLICT)
            elif new_status == Order.STATUS_IN_PROGRESS:
                if not is_provider:
                    return Response({'detail': 'Только специалист может начать выполнение.'}, status=status.HTTP_403_FORBIDDEN)
            elif new_status == Order.STATUS_COMPLETED:
                if not is_provider:
                    return Response({'detail': 'Только специалист может завершить заказ.'}, status=status.HTTP_403_FORBIDDEN)
            elif new_status == Order.STATUS_CANCELLED:
                # customer can cancel pending/accepted; provider can cancel pending/accepted
                if not (is_customer or is_provider):
                    return Response({'detail': 'Нет доступа.'}, status=status.HTTP_403_FORBIDDEN)
                if is_customer and order.status not in [Order.STATUS_PENDING, Order.STATUS_ACCEPTED]:
                    return Response({'detail': 'Нельзя отменить заказ на этом этапе.'}, status=status.HTTP_400_BAD_REQUEST)
                if is_provider and order.status not in [Order.STATUS_PENDING, Order.STATUS_ACCEPTED]:
                    return Response({'detail': 'Нельзя отменить заказ на этом этапе.'}, status=status.HTTP_400_BAD_REQUEST)

            allowed = ALLOWED_TRANSITIONS.get(order.status, set())
            if new_status not in allowed:
                return Response({'detail': f'Недопустимый переход статуса: {order.status} -> {new_status}.'}, status=status.HTTP_400_BAD_REQUEST)

            old_status = order.status
            order.status = new_status
            if new_status == Order.STATUS_CANCELLED:
                order.cancel_reason = note
            order.save()
            OrderStatusHistory.objects.create(order=order, old_status=old_status, new_status=new_status, changed_by=user, note=note)

            # side effects
            if new_status == Order.STATUS_ACCEPTED:
                create_notification(order.customer, 'Заказ принят', f'Специалист принял заказ #{order.id}.', 'order_accepted', {'order_id': order.id})
            elif new_status == Order.STATUS_CANCELLED:
                target = order.provider.user if is_customer else order.customer
                create_notification(target, 'Заказ отменён', f'Заказ #{order.id} был отменён.', 'order_cancelled', {'order_id': order.id})
            elif new_status == Order.STATUS_COMPLETED:
                # update provider stats
                profile = order.provider
                profile.completed_orders_count = profile.orders.filter(status=Order.STATUS_COMPLETED).count()
                profile.save(update_fields=['completed_orders_count'])
                # auto-create home maintenance record when order is linked to a property
                if order.property_id:
                    from home.models import MaintenanceRecord
                    MaintenanceRecord.objects.get_or_create(
                        order=order,
                        defaults={
                            'property_id': order.property_id,
                            'equipment_id': order.equipment_id,
                            'service_category': getattr(order.service.category, 'name', ''),
                            'title': f'Работа по заказу #{order.id}: {order.service.name}',
                            'description': order.description or '',
                            'performed_at': timezone.localdate(),
                            'cost': order.price,
                        }
                    )
                create_notification(order.customer, 'Заказ завершён', f'Заказ #{order.id} завершён. Оставьте отзыв.', 'order_completed', {'order_id': order.id})
            elif new_status == Order.STATUS_IN_PROGRESS:
                create_notification(order.customer, 'Заказ в работе', f'Специалист начал выполнение заказа #{order.id}.', 'order_in_progress', {'order_id': order.id})

        order.refresh_from_db()
        return Response(OrderSerializer(order, context={'request': request}).data)
