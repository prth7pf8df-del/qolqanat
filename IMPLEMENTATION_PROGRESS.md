# Qolqanat Implementation Progress

Date: 2026-12-17 (latest increment)
Working tree: local changes in existing project (no commit/push). No unrelated user changes reverted.

## Latest increment (real code)
- **Payments backend hardened (real-provider adapter architecture):** `Payment` extended with provider/idempotency/checkout_url/platform_fee/provider_amount/webhook fields; `PaymentEvent` log for idempotent webhook processing; provider adapter layer (`payments/providers.py`) with explicit `TestPaymentProvider` and configurable `ExternalCheckoutProvider` (checkout URL + HMAC webhook signature verification). Endpoints: create/status/webhook. External payments are marked non-test and require webhook confirmation (source of truth = server status). Test mode remains explicit.
- **Home Passport ↔ Orders integration:** `Order.property`/`Order.equipment` FKs added; order create serializer validates ownership; on order completion backend auto-creates `MaintenanceRecord` for linked property/equipment.
- **AI ↔ Orders integration (plumbing):** `Order.ai_analysis`/`is_emergency` supported; Flutter create-order route/repo/screen accept prefilled description/analysisId/price (prefill plumbing). 
- **Migrations applied:** `orders/0002`, `orders/0003`, `payments/0002`.
- **Tests:** backend full suite passing (**29 tests OK**). Flutter analyze: **0 errors** (warnings/info only).

## Status of the 4 requested core features (honest)

| Feature | Backend | API | Flutter | Tests | Status |
|---|---|---|---|---|---|
| 1. 2GIS Maps & Location / Live Tracking | Not implemented (no live location model/Channels tracking endpoint) | No | Fallback map screen only (no live 2GIS SDK/tracking) | No | Not implemented / Blocked by 2GIS SDK+key |
| 2. Real Payment System | Partial (adapter architecture, webhook+signature hook, idempotency, status source-of-truth, fee fields) | Partial (create/pay/status/webhook) | Partial (existing test/cash UI; not updated for external checkout/webhook status polling) | Existing tests only | Partially implemented (real provider requires credentials/config) |
| 3. AI Home Problem Diagnosis (end-to-end) | Partial (real LLM integration, analysis storage, order linkage) | Partial | Partial (assistant/vision screens + order prefill plumbing) | Partial (mocked backend test) | Partially implemented (requires AI_API_KEY) |
| 4. Digital Home Passport | Partial (properties/equipment/records/reminders CRUD + auto maintenance record on completed linked order) | Partial | Partial (basic My Home screen; no property/equipment picker in order form, no docs/warranty/media/full UI) | Partial (backend tests) | Partially implemented |

## External keys/config required (owner)
- `AI_API_KEY` (+ optional `AI_API_BASE_URL`, `AI_MODEL`, `AI_VISION_MODEL`).
- 2GIS SDK Maven access + `dgissdk.key` + 2GIS routing/location services config.
- Real payment provider credentials (set `PAYMENT_PROVIDER_NAME`, `PAYMENT_CHECKOUT_BASE_URL`, `PAYMENT_WEBHOOK_SECRET` etc.) and webhook registration.
- Firebase `google-services.json` + `FIREBASE_CREDENTIALS_JSON` for real push.

## Exact next tasks
1. 2GIS: add `OrderLocation`/provider location endpoints + Channels tracking consumer with auth/order-permission checks; Flutter location permission + map SDK integration/fallback.
2. Payments: update Flutter payment UI for external checkout URL/status polling; add backend tests for webhook signature/idempotency; add refund model/flow.
3. AI end-to-end: add "create order from analysis" button in assistant/vision using matched provider+service; save photos/analysis into order; show estimate.
4. Home Passport: add property/equipment selection in order form; warranty/docs/photos/reminder scheduler (Celery/cron) and notifications.
5. Full regression tests + APK rebuild + production-safe migration check. 

## Validation update — 2026-12-18

This update supersedes the older test counts above. The full current Django suite passes (60 tests) using Django's temporary test database; the catalog-specific suite passes 24 tests. `manage.py check` passes and `makemigrations --check --dry-run` reports no model drift. Flutter has 14 passing tests and the Android debug APK builds. `flutter analyze` reports no errors in the files changed for this increment, but exits non-zero for 15 informational lints in other existing files. No Railway deployment or production migration was run. The app locale is still pinned to Russian; catalog payloads/models now carry KK/RU/EN labels.
