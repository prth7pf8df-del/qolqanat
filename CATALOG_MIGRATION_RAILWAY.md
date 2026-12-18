# Railway backend and catalog rollout

This is a deployment runbook only. No Railway migration, write request, deploy, or environment-variable change was performed during this work.

## What the local backend adds

- The Django URL configuration mounts the passport APIs at `/api/home/`; the property collection is `/api/home/properties/` and requires JWT authentication. The production service currently returns 404 for that path, so it needs a backend release that includes `home` in `INSTALLED_APPS` and `config.urls`.
- `catalog.0002_seed_service_categories` inserts missing root categories by slug.
- `catalog.0003_category_parent` adds a nullable parent link.
- `catalog.0004_service_pricing_type` adds `pricing_type`; it labels existing positive `base_price` values as fixed and zero/non-positive values as quote-required without changing the stored amounts.
- `catalog.0005_seed_kyzylorda_services` adds missing child categories and service descriptions using stable slugs. Seed services have `base_price=0` and `pricing_type=on_request`; no providers, provider offers, reviews, ratings, or availability are fabricated. Existing category/service rows with matching slugs are preserved.
- `catalog.0006_providerservice_created_at_and_more` adds provider-offer pricing mode, per-service experience, and creation timestamp; old positive prices remain fixed and zero prices become quote-required.\n- `catalog.0007_catalog_localization_and_assets` adds KK/RU/EN metadata and local asset paths, creates missing asset-backed services by stable category/slug, groups furniture/painting under broader categories, and retains all rows. It reassigns a small set of seeded Service.category foreign keys without changing Service IDs, ProviderService links, or Order snapshots.
- `accounts.0003_providerportfolioitem` adds provider-owned portfolio image metadata.
- `orders.0004_order_provider_service` links new orders to the selected offer while retaining the order's service and agreed-price snapshot.
- The passport and order relationships are already represented by `home.0001_initial` and `orders.0003_order_equipment_order_property`. The local migration graph marks these applied; confirm production state before release.

Migrations `0002` and `0005` are safe to retry because they use `get_or_create` and have no-op reverse data operations. Do not reverse `0003` after parent relationships have been entered: dropping the column loses those links. Reversing `0004` drops pricing mode metadata. Review rollback separately; never use `flush` or recreate the database.

## Safe production sequence

1. Take a current Railway PostgreSQL backup and verify it restores to a separate staging database. Keep production untouched during the restore test.
2. Confirm Railway's backend release and web processes use the same backend commit and the same PostgreSQL service/`DATABASE_URL`. Do not print or copy the URL into logs or Git.
3. Deploy backend code only after approval. Ensure the release process is configured to run migrations before the new web process serves traffic. The repository Procfile release command runs `python manage.py migrate && python manage.py collectstatic --noinput`; do not trigger it until the backup and plan have been reviewed.
4. In the Railway backend shell, record migration state and inspect the complete plan:

   ```sh
   python manage.py showmigrations accounts catalog home orders
   python manage.py migrate --plan
   ```

   Expected new operations when all marketplace migrations are pending (Django orders them according to dependencies):

   ```text
   catalog.0002_seed_service_categories
   catalog.0003_category_parent
   catalog.0004_service_pricing_type
   catalog.0005_seed_kyzylorda_services
   catalog.0006_providerservice_created_at_and_more
   accounts.0003_providerportfolioitem
   orders.0004_order_provider_service
   ```

   Also review pending `home` migrations. Stop if the plan contains any unexpected operation or if the deployed code and migration files do not match.
5. After review, run the complete migration plan (this also applies pending passport/order migrations when required):

   ```sh
   python manage.py migrate --noinput
   ```

   Do not target only the catalog if the full plan shows required pending migrations for `home` or `orders`.
6. Verify state and API responses:

   ```sh
   python manage.py showmigrations accounts catalog home orders
   python manage.py migrate --plan
   ```

   Read-only smoke checks:

   ```text
   GET /api/categories/
   GET /api/services/
   GET /api/providers/
   GET /api/home/properties/  (expect 401 without a token, 200 with a valid user token)
   GET /api/auth/providers/<id>/
   ```

   Verify existing users, orders and payments remain present using the approved read-only monitoring path. Keep the backup until the smoke checks pass.

## Current verified production observations

On the last read-only API check, categories and services returned HTTP 200 with zero rows, providers returned one row, and `/api/home/properties/` returned 404. Production migration state and release logs were not available, so it is not known whether any of the local migrations have run there. The planned catalog seed will create categories and quote-priced services, but will not create provider accounts/offers. The API will only return specialists for service filters after real provider offers are configured. Portfolio uploads use Django's configured media storage; current settings point to local `MEDIA_ROOT`, so durable media storage must be configured before enabling uploads in Railway.

