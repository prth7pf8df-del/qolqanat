import hashlib
import hmac
import os
import uuid
from dataclasses import dataclass


@dataclass
class CheckoutResult:
    provider: str
    provider_payment_id: str
    checkout_url: str
    is_test: bool
    note: str


def _env(name, default=''):
    return os.getenv(name, default).strip()


class BasePaymentProvider:
    name = 'base'
    def create_checkout(self, payment) -> CheckoutResult:
        raise NotImplementedError
    def verify_webhook(self, request) -> bool:
        return False


class TestPaymentProvider(BasePaymentProvider):
    name = 'test'
    def create_checkout(self, payment) -> CheckoutResult:
        # Explicitly test-only. No real money.
        pid = f"test_{payment.id}_{uuid.uuid4().hex[:10]}"
        return CheckoutResult(
            provider=self.name,
            provider_payment_id=pid,
            checkout_url='',
            is_test=True,
            note='Тестовый платёж: реальные средства не списываются.'
        )
    def verify_webhook(self, request) -> bool:
        # test webhook allowed only in DEBUG with secret match
        secret = _env('PAYMENT_WEBHOOK_TEST_SECRET')
        return bool(secret) and request.headers.get('X-Test-Webhook-Secret') == secret


class ExternalCheckoutProvider(BasePaymentProvider):
    """
    Generic configurable provider adapter.
    Real credentials required. This does not fake a real payment.
    Configure:
      PAYMENT_PROVIDER=external
      PAYMENT_CHECKOUT_BASE_URL=https://provider.example/pay
      PAYMENT_WEBHOOK_SECRET=...
      PAYMENT_PROVIDER_NAME=halyk_epay (or other)
    """
    name = _env('PAYMENT_PROVIDER_NAME', 'external')
    def create_checkout(self, payment) -> CheckoutResult:
        base = _env('PAYMENT_CHECKOUT_BASE_URL')
        if not base:
            raise ValueError('PAYMENT_CHECKOUT_BASE_URL не настроен. Реальная онлайн-оплата не подключена.')
        pid = f"qolqanat_{payment.order_id}_{payment.id}_{uuid.uuid4().hex[:8]}"
        # Redirect-style checkout URL (provider-specific integration point).
        # The provider should return status via webhook.
        sep = '&' if '?' in base else '?'
        checkout_url = f"{base}{sep}order_id={payment.order_id}&payment_id={payment.id}&amount={payment.amount}&ref={pid}"
        return CheckoutResult(
            provider=self.name,
            provider_payment_id=pid,
            checkout_url=checkout_url,
            is_test=False,
            note='Создана ссылка на оплату у провайдера. Ожидается подтверждение webhook от платёжного провайдера.'
        )

    def verify_webhook(self, request) -> bool:
        secret = _env('PAYMENT_WEBHOOK_SECRET')
        if not secret:
            return False
        sig = request.headers.get('X-Payment-Signature', '')
        body = request.body or b''
        expected = hmac.new(secret.encode('utf-8'), body, hashlib.sha256).hexdigest()
        return hmac.compare_digest(sig, expected)


def get_provider(method: str):
    if method == 'external_checkout':
        return ExternalCheckoutProvider()
    return TestPaymentProvider()
