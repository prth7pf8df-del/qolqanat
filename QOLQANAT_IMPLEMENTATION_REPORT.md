# Qolqanat implementation status

Updated: 2026-12-18. This is a repository snapshot, not a production deployment report.

## Current implementation in the working tree

| Area | State |
|---|---|
| Flutter | Flutter/Riverpod/GoRouter/Dio app with customer/provider flows, service catalog/details, orders, provider offers, chat, notification handling, AI screens and Home Passport screen. |
| Authentication | Django JWT registration/login/refresh/logout and Google ID-token endpoint; JWT auth remains Django-based. |
| Catalog | Categories, subcategories, services and provider offers use Django API data. Seed rows use stable identifiers; no provider accounts or reviews are fabricated. Seven top-level consumer categories are grouped from existing records. |
| Orders | Order/provider-offer linkage snapshots the agreed price; validation and status handling are backend-side. |
| Chat | Django REST and Channels WebSocket chat routes are present; JWT middleware and participant checks are in the backend. |
| Notifications | Android FCM initialization, device token registration, refresh handling and notification routing are present in code. A real push has not been verified on a physical device in this run. |
| Payments | Backend test-provider and external-checkout adapter paths exist. No live Kazakhstan merchant credentials or real settlement were tested. |
| AI Home Assistant | Backend AI endpoints and Flutter assistant/vision flows exist. Live inference requires an owner-configured API key and was not tested here. |
| Home Passport | Property, equipment and maintenance record APIs/models plus a basic Flutter screen are present. Production data and production migrations were not touched. |
| Maps | Map screen and 2GIS SDK integration/config references exist. Live order tracking has not been implemented or verified. |
| Localization | Catalog name metadata supports KK/RU/EN. The app still pins the overall Material locale to Russian; the complete UI is not localized. |

## Validation in this working tree

- Django: full suite **60 passed**; `manage.py check` passed; `makemigrations --check --dry-run` reported no model drift.
- Flutter: **14 tests passed**; debug APK built at `build/app/outputs/flutter-apk/app-debug.apk`.
- Flutter analyze: no errors in files changed for this work; the command exits non-zero because it reports 15 existing informational lints in other files.
- Asset tests load all 28 category/service images and 39 icon files.

## Production status before any deployment

- Read-only GET returned `/api/health/` = 200, `/api/categories/` = 200 with zero rows, `/api/services/` = 200 with zero rows.
- No Railway migration or deployment was run. The Railway CLI is not linked to a project in this environment, so deployment logs/variables cannot be inspected through that CLI.
- The backend Procfile has a `release` command that runs `python manage.py migrate`; a push to the auto-deployed `main` branch would therefore trigger production migrations. Review the pending plan and obtain an explicit decision before triggering that release.
- The local `manage.py migrate --plan` reports pending `accounts.0003_providerportfolioitem`, `catalog.0002`–`catalog.0007`, and `orders.0004_order_provider_service`. Actual Railway migration state is unknown.

No production database, environment variable, or service was modified in this work.
