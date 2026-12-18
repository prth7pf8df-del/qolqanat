# Qolqanat (Қолқанат)

Qolqanat — мобильное приложение-маркетплейс бытовых услуг для Казахстана (MVP).

Пользователи могут:
- регистрироваться и входить в аккаунт;
- переключаться между режимами **Клиент** и **Специалист** в одном аккаунте;
- искать услуги и специалистов;
- создавать заказы, отслеживать статусы, общаться в чате;
- оставлять отзывы после завершения заказа;
- (специалист) управлять профилем, услугами, принимать/отклонять заявки.

## Стек

- **Mobile:** Flutter (Dart), Material 3, Riverpod, GoRouter, Dio, flutter_secure_storage, 2GIS (`dgis_mobile_sdk_map`)
- **Backend:** Django + Django REST Framework + SimpleJWT + Django Channels
- **DB:** PostgreSQL (локально есть fallback на SQLite для быстрого запуска)
- **Realtime:** WebSocket (Channels)
- **Push:** Firebase Cloud Messaging (интеграция подготовлена)
- **Deploy:** Railway (Procfile + env)

## Структура

```text
qolqanat/
  lib/                    # Flutter app (feature-based)
    core/                 # config/network/router/theme/storage/widgets
    features/             # auth, catalog, providers, orders, chat, payments, reviews, profile, map, notifications
  backend/                # Django project
    config/               # settings/urls/asgi
    accounts/             # user, customer/provider profiles, auth
    catalog/              # categories, services, provider services, addresses
    orders/               # orders, photos, status history
    chatapp/              # conversations/messages + websocket
    payments/             # test payment module
    reviews/              # reviews & rating
    notifications/        # in-app notifications + device tokens
```

## Backend: запуск локально

> Требования: Python 3.11+

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
python manage.py migrate
python manage.py seed_demo
python manage.py runserver 0.0.0.0:8000
```

API будет доступен на `http://127.0.0.1:8000/api/`.

### Демо-аккаунты (после `seed_demo`)
- Клиент: `customer@qolqanat.kz` / `Customer123!`
- Специалист: `provider@qolqanat.kz` / `Provider123!`
- Специалист 2: `plumber@qolqanat.kz` / `Provider123!`

### Полезные эндпоинты
- `POST /api/auth/register/`
- `POST /api/auth/login/` (JWT)
- `POST /api/auth/refresh/`
- `GET/PATCH /api/auth/me/`
- `POST /api/auth/switch-role/`
- `GET /api/categories/`, `GET /api/services/`
- `GET /api/providers/`, `GET /api/auth/providers/<id>/`
- `GET/POST /api/orders/`, `GET /api/orders/<id>/`, `POST /api/orders/<id>/status/`
- `GET/POST /api/conversations/`, `GET/POST /api/conversations/<id>/messages/`
- `POST /api/payments/create/`, `POST /api/payments/<id>/pay/`
- `GET/POST /api/reviews/`
- `GET /api/notifications/`, `POST /api/device-tokens/`
- WebSocket: `ws://<host>/ws/chat/<conversation_id>/?token=<JWT_ACCESS>`

## Flutter: запуск

> Требования: Flutter SDK (проверено на Flutter 3.35.x / Dart 3.9.x)

```powershell
flutter pub get
flutter run
```

По умолчанию приложение использует:
- API: `http://10.0.2.2:8000/api` (Android emulator -> локальный backend)
- WS: `ws://10.0.2.2:8000/ws`

Для другого адреса:

```powershell
flutter run --dart-define=API_BASE_URL=https://your-backend.up.railway.app/api --dart-define=WS_BASE_URL=wss://your-backend.up.railway.app/ws
```

## 2GIS карта

В проекте подключён `dgis_mobile_sdk_map` и экран карты со списком специалистов (fallback).
Для полноценной работы карты нужен ключ 2GIS (`dgissdk.key`/настройка SDK по документации 2GIS).

Если ключ/SDK недоступны, приложение показывает понятную ошибку и fallback-список специалистов (без краша).

## Firebase Push (FCM)

Код интеграции подготовлен:
- Flutter хранит зависимости и может быть расширен регистрацией токена;
- Backend хранит device tokens (`/api/device-tokens/`) и отправляет push при наличии `FIREBASE_CREDENTIALS_JSON`.

### Firebase Cloud Messaging setup

- Android uses the existing `android/app/google-services.json`; its registered package must remain identical to `applicationId` (`com.example.qolqanat`). Confirm in Firebase Console that this file belongs to the intended Qolqanat Firebase project before release.
- The Android Google Services Gradle plugin is configured in `settings.gradle.kts` and applied by the app module. FlutterFire manages the native Firebase SDK dependencies; do not add separate Firebase Messaging dependencies to Gradle.
- In Railway Variables, set `FIREBASE_PROJECT_ID` and `FIREBASE_CREDENTIALS_JSON`. Create a Firebase Admin service account in Firebase Console, then store its full JSON value as the Railway secret variable. Never add this JSON or its private key to the repository or Flutter app.
- Deploy the backend migration `notifications.0002_devicetoken_device_id_alter_devicetoken_token_and_more` before using device registration.
- iOS push is not configured yet: add the matching `GoogleService-Info.plist`, APNs credentials in Firebase, and FlutterFire iOS options before enabling iOS messaging.

### Google Sign-In setup

- Register the existing Android `applicationId` in Google Cloud/Firebase OAuth configuration, and add the SHA-1 fingerprints for each debug/release signing certificate. The bundled Firebase config currently contains Android and Web OAuth client entries, but confirm that they belong to the intended Qolqanat Google Cloud project before release.
- Set Railway variable `GOOGLE_OAUTH_CLIENT_ID` to the Web OAuth client ID. Build Flutter with `--dart-define=GOOGLE_WEB_CLIENT_ID=<same Web OAuth client ID>`; the ID is public client configuration, while client secrets must never be placed in Flutter.
- The Django endpoint is `POST /api/auth/google/` with `{"id_token":"..."}`. It verifies the token server-side and returns Django JWTs. Existing password accounts with a matching Google email receive `409 account_link_required`; automatic takeover/linking is disabled.
- The accounts migration adding `google_sub` must be deployed and applied on Railway before using this endpoint. Set Google OAuth credentials in Railway Variables; do not commit service-account or client-secret material.

Чтобы включить полностью:
1. Создать Firebase project и Android app (`com.example.qolqanat`).
2. Добавить `android/app/google-services.json`.
3. Включить Google Services plugin в Android Gradle (если используете полный Firebase-пайплайн).
4. Передать `FIREBASE_CREDENTIALS_JSON` в backend env.

Без Firebase конфигурации остальные функции приложения работают.

## Railway (backend)

В `backend/` есть:
- `Procfile` (migrate + collectstatic + daphne)
- `runtime.txt`
- `.env.example`

Базовые переменные: `SECRET_KEY`, `DEBUG`, `DATABASE_URL` (или DB_*), `ALLOWED_HOSTS`, `CORS_*`, `CSRF_TRUSTED_ORIGINS`.

## Тесты / проверка

Backend:
```powershell
cd backend
.\.venv\Scripts\python manage.py test
```

Flutter:
```powershell
flutter analyze
flutter test
flutter build apk --debug
```

## Важные ограничения MVP

- Оплата — **тестовая** (симуляция). Реальные карты/списания не поддерживаются.
- 2GIS требует ключ/SDK-конфигурацию; без неё используется fallback.
- Для FCM нужна внешняя Firebase конфигурация (ключи/файлы).
- Медиа-файлы в локальном режиме сохраняются в `backend/media/` (для продакшена подключите облачное хранилище).

## Что нужно настроить вручную (внешние ключи)

- 2GIS SDK key / `dgissdk.key`
- Firebase (`google-services.json`, credentials JSON)
- Railway env vars / PostgreSQL DATABASE_URL
- (опционально) Cloudinary credentials для хранения изображений
