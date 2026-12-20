import json
import uuid
from decimal import Decimal
from django.db import transaction
from django.shortcuts import get_object_or_404
from django.utils import timezone
from rest_framework import generics, permissions, serializers, status
from rest_framework.response import Response
from rest_framework.views import APIView

from orders.models import Order
from .models import Payment, PaymentEvent, SavedCard
from .serializers import PaymentSerializer, PaymentCreateSerializer, SavedCardSerializer
from .providers import get_provider


class PaymentListView(generics.ListAPIView):
    serializer_class = PaymentSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Payment.objects.filter(user=self.request.user).select_related('order')


MAX_SAVED_CARDS = 5


class SavedCardListCreateView(generics.ListCreateAPIView):
    """The customer's saved cards. Only the test provider exists for now:
    it stores brand, last four digits and expiry, and nothing is ever charged."""
    serializer_class = SavedCardSerializer
    permission_classes = [permissions.IsAuthenticated]
    pagination_class = None

    def get_queryset(self):
        return SavedCard.objects.filter(user=self.request.user)

    def perform_create(self, serializer):
        user = self.request.user
        cards = SavedCard.objects.filter(user=user)
        if cards.count() >= MAX_SAVED_CARDS:
            raise serializers.ValidationError({'detail': f'Можно сохранить не больше {MAX_SAVED_CARDS} карт.'})
        with transaction.atomic():
            make_default = serializer.validated_data.get('is_default') or not cards.exists()
            if make_default:
                cards.update(is_default=False)
            serializer.save(
                user=user, provider='test', is_test=True, is_default=make_default,
                token=f'test_card_{uuid.uuid4().hex}',
            )


class SavedCardDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = SavedCardSerializer
    permission_classes = [permissions.IsAuthenticated]
    http_method_names = ['get', 'patch', 'delete']

    def get_queryset(self):
        return SavedCard.objects.filter(user=self.request.user)

    def perform_update(self, serializer):
        # Only the default flag and expiry can change; the card itself can't.
        with transaction.atomic():
            if serializer.validated_data.get('is_default'):
                SavedCard.objects.filter(user=self.request.user).update(is_default=False)
            serializer.save()

    def perform_destroy(self, instance):
        with transaction.atomic():
            was_default = instance.is_default
            user = instance.user
            instance.delete()
            if was_default:
                nxt = SavedCard.objects.filter(user=user).first()
                if nxt:
                    nxt.is_default = True
                    nxt.save(update_fields=['is_default'])


class PaymentCreateView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        serializer = PaymentCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        order = get_object_or_404(Order, pk=serializer.validated_data['order'], customer=request.user)
        method = serializer.validated_data['method']
        card = None
        card_id = serializer.validated_data.get('card')
        if card_id:
            card = get_object_or_404(SavedCard, pk=card_id, user=request.user)
            if method != 'card_test':
                return Response({'card': 'Карту можно выбрать только для оплаты картой.'}, status=status.HTTP_400_BAD_REQUEST)
        with transaction.atomic():
            existing = Payment.objects.select_for_update().filter(order=order).first()
            if existing:
                return Response(PaymentSerializer(existing).data)

            amount = order.price or Decimal('0')
            platform_fee = (amount * Decimal('0.10')).quantize(Decimal('0.01'))  # 10% platform fee
            provider_amount = (amount - platform_fee).quantize(Decimal('0.01'))
            provider = get_provider(method)
            try:
                checkout = provider.create_checkout(type('P', (), {'id': 0, 'order_id': order.id, 'amount': amount})())
            except Exception:
                # We'll create payment record then fill provider info; for external config errors return 400.
                checkout = None
            if method == 'external_checkout':
                # real provider requires config
                try:
                    # create temp object for id generation after save? easier generate here
                    pass
                except Exception:
                    pass
            payment = Payment.objects.create(
                order=order,
                user=request.user,
                amount=amount,
                platform_fee=platform_fee,
                provider_amount=provider_amount,
                method=method,
                card=card,
                provider='test' if method != 'external_checkout' else 'external',
                status=Payment.STATUS_PENDING,
                is_test=(method != 'external_checkout'),
                idempotency_key=uuid.uuid4().hex,
                note='Тестовая оплата. Реальные средства не списываются.' if method != 'external_checkout' else 'Ожидает подтверждения платёжного провайдера.',
            )
            try:
                checkout = get_provider(method).create_checkout(payment)
                payment.provider = checkout.provider
                payment.provider_payment_id = checkout.provider_payment_id
                payment.checkout_url = checkout.checkout_url
                payment.is_test = checkout.is_test
                payment.note = checkout.note
                payment.save(update_fields=['provider', 'provider_payment_id', 'checkout_url', 'is_test', 'note', 'updated_at'])
            except ValueError as e:
                payment.note = str(e)
                payment.save(update_fields=['note', 'updated_at'])
                return Response({'detail': str(e), 'payment': PaymentSerializer(payment).data}, status=status.HTTP_400_BAD_REQUEST)
        return Response(PaymentSerializer(payment).data, status=status.HTTP_201_CREATED)


class PaymentPayView(APIView):
    """Manual test/cash confirmation. Real external payments are confirmed by webhook."""
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, pk):
        payment = get_object_or_404(Payment, pk=pk, user=request.user)
        if payment.method == Payment.METHOD_EXTERNAL:
            return Response({'detail': 'Онлайн-оплата подтверждается только webhook от платёжного провайдера.', 'payment': PaymentSerializer(payment).data}, status=400)
        if payment.status == Payment.STATUS_PAID:
            return Response(PaymentSerializer(payment).data)
        if payment.method == Payment.METHOD_CASH:
            payment.note = 'Оплата наличными: ожидает подтверждения при выполнении.'
            payment.save(update_fields=['note', 'updated_at'])
            return Response(PaymentSerializer(payment).data)
        # test card simulation only
        payment.status = Payment.STATUS_PAID
        payment.is_test = True
        payment.note = 'Тестовая оплата успешно проведена. Реальные средства не списывались.'
        payment.save(update_fields=['status', 'is_test', 'note', 'updated_at'])
        return Response(PaymentSerializer(payment).data)


class PaymentStatusView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request, pk):
        payment = get_object_or_404(Payment, pk=pk, user=request.user)
        # Source of truth is server-side status (updated by webhook or test action)
        return Response(PaymentSerializer(payment).data)


class PaymentWebhookView(APIView):
    """Provider webhook endpoint. Verifies signature and is idempotent."""
    authentication_classes = []
    permission_classes = [permissions.AllowAny]

    def post(self, request):
        # provider name from query or header
        provider_name = request.query_params.get('provider') or request.headers.get('X-Payment-Provider') or 'external'
        # Parse payload
        try:
            payload = request.data if isinstance(request.data, dict) else json.loads(request.body.decode('utf-8'))
        except Exception:
            payload = {}

        # verify signature
        # We pick provider by method hint; default to external
        method_hint = 'external_checkout' if provider_name != 'test' else 'card_test'
        provider = get_provider(method_hint)
        if not provider.verify_webhook(request):
            return Response({'detail': 'Invalid webhook signature'}, status=400)

        event_id = str(payload.get('event_id') or payload.get('id') or payload.get('payment_id') or '')
        provider_payment_id = str(payload.get('provider_payment_id') or payload.get('payment_id') or payload.get('ref') or '')
        status_value = str(payload.get('status') or '').lower()

        if not event_id:
            # derive deterministic idempotency key
            event_id = hashlib_sha256(json.dumps(payload, sort_keys=True, ensure_ascii=False))

        with transaction.atomic():
            event, created = PaymentEvent.objects.get_or_create(
                provider=provider_name,
                event_id=event_id,
                defaults={'payload': payload},
            )
            if not created:
                return Response({'ok': True, 'idempotent': True})

            payment = None
            if provider_payment_id:
                payment = Payment.objects.select_for_update().filter(provider_payment_id=provider_payment_id).first()
            if not payment and payload.get('order_id'):
                payment = Payment.objects.select_for_update().filter(order_id=payload.get('order_id')).first()
            if not payment:
                return Response({'detail': 'Payment not found'}, status=404)

            mapped = Payment.STATUS_PENDING
            if status_value in ['paid', 'success', 'succeeded', 'completed']:
                mapped = Payment.STATUS_PAID
            elif status_value in ['failed', 'error', 'cancelled', 'canceled']:
                mapped = Payment.STATUS_FAILED
            elif status_value in ['refunded', 'refund']:
                mapped = Payment.STATUS_REFUNDED

            payment.status = mapped
            payment.webhook_verified = True
            payment.raw_provider_payload = payload
            payment.is_test = False if provider_name != 'test' else payment.is_test
            payment.note = f'Статус обновлён webhook провайдера ({provider_name}).'
            payment.save(update_fields=['status', 'webhook_verified', 'raw_provider_payload', 'is_test', 'note', 'updated_at'])
            event.payment = payment
            event.save(update_fields=['payment'])
        return Response({'ok': True})


def hashlib_sha256(value: str) -> str:
    import hashlib
    return hashlib.sha256(value.encode('utf-8')).hexdigest()
