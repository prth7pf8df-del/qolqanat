from rest_framework import generics, permissions, status
from rest_framework.response import Response
from rest_framework.views import APIView
from django.shortcuts import get_object_or_404
from .models import Payment
from .serializers import PaymentSerializer, PaymentCreateSerializer
from orders.models import Order


class PaymentListView(generics.ListAPIView):
    serializer_class = PaymentSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Payment.objects.filter(user=self.request.user).select_related('order')


class PaymentCreateView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        serializer = PaymentCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        order = get_object_or_404(Order, pk=serializer.validated_data['order'], customer=request.user)
        if hasattr(order, 'payment'):
            return Response(PaymentSerializer(order.payment).data)
        method = serializer.validated_data['method']
        payment = Payment.objects.create(
            order=order,
            user=request.user,
            amount=order.price,
            method=method,
            status=Payment.STATUS_PENDING,
            is_test=True,
            note='Тестовая оплата. Реальные средства не списываются.' if method == 'card_test' else 'Оплата наличными при выполнении.'
        )
        return Response(PaymentSerializer(payment).data, status=status.HTTP_201_CREATED)


class PaymentPayView(APIView):
    """Simulate payment processing. No real card data accepted."""
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, pk):
        payment = get_object_or_404(Payment, pk=pk, user=request.user)
        if payment.status == Payment.STATUS_PAID:
            return Response(PaymentSerializer(payment).data)
        if payment.method == Payment.METHOD_CASH:
            payment.note = 'Оплата наличными: ожидает подтверждения при выполнении.'
            payment.save(update_fields=['note', 'updated_at'])
            return Response(PaymentSerializer(payment).data)
        # Simulate success without taking any card data
        payment.status = Payment.STATUS_PAID
        payment.note = 'Тестовая оплата успешно проведена. Реальные средства не списывались.'
        payment.save(update_fields=['status', 'note', 'updated_at'])
        return Response(PaymentSerializer(payment).data)
