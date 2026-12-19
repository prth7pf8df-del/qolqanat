"""Adds showcase specialists so the app can be shown before launch.

    python manage.py seed_showcase_providers            # add or refresh
    python manage.py seed_showcase_providers --dry-run  # show the plan only
    python manage.py seed_showcase_providers --remove   # delete them all
    python manage.py seed_showcase_providers --phones   # give them demo phones
    python manage.py seed_showcase_providers --portfolio  # add work photos

Every account it creates uses an @showcase.qolqanat.invalid email, has no
usable password and no reviews, so they are easy to find and remove before
launch. It only adds rows; it never changes other users, the catalogue or
orders. Services are matched by name in the existing catalogue.
"""
import random
from pathlib import Path

from django.core.files import File
from django.contrib.auth import get_user_model
from django.core.management.base import BaseCommand
from django.db import transaction

from accounts.models import CustomerProfile, ProviderPortfolioItem, ProviderProfile
from catalog.models import ProviderService, Service

DOMAIN = 'showcase.qolqanat.invalid'

CITIES = {
    'Кызылорда': (44.8488, 65.4823),
    'Алматы': (43.2389, 76.8897),
    'Астана': (51.1694, 71.4491),
}

# (slug, first, last, city, years, about, [(service keywords, price, unit)])
PROS = [
    ('aigerim-n', 'Айгерим', 'Нурланова', 'Кызылорда', 6,
     'Генеральная и поддерживающая уборка квартир и домов. Свои средства и инвентарь.',
     [(['генеральная уборка'], 18000, 'за услугу'), (['уборка кухни'], 9000, 'за услугу'), (['мягкой мебели'], 7000, 'за услугу')]),
    ('erlan-s', 'Ерлан', 'Сапаров', 'Кызылорда', 9,
     'Электрик: розетки, освещение, диагностика проводки. Работаю аккуратно, убираю за собой.',
     [(['розетки', 'выключател'], 2500, 'за услугу'), (['светильник'], 4000, 'за услугу'), (['проводки'], 6000, 'за услугу')]),
    ('marat-k', 'Марат', 'Кенжебаев', 'Кызылорда', 11,
     'Сантехник. Протечки, смесители, засоры, водонагреватели.',
     [(['протечк'], 5000, 'за услугу'), (['смесител'], 4500, 'за услугу'), (['слив', 'засор'], 5000, 'за услугу'), (['водонагревател'], 7000, 'за услугу')]),
    ('dana-t', 'Дана', 'Тулегенова', 'Кызылорда', 4,
     'Сборка и навеска мебели, полки, карнизы, мелкий ремонт по дому.',
     [(['сборка корпусной'], 6000, 'за услугу'), (['карниз', 'полк'], 3000, 'за услугу'), (['крепление мебели'], 3000, 'за услугу')]),
    ('askar-b', 'Аскар', 'Бекмуханов', 'Алматы', 8,
     'Ремонт и диагностика стиральных машин, холодильников и посудомоек.',
     [(['стиральной'], 6000, 'за услугу'), (['холодильник'], 7000, 'за услугу'), (['посудомоечн'], 6500, 'за услугу')]),
    ('saltanat-o', 'Салтанат', 'Омарова', 'Алматы', 5,
     'Уборка квартир, уборка кухни и чистка вытяжек.',
     [(['генеральная уборка'], 22000, 'за услугу'), (['уборка кухни'], 11000, 'за услугу'), (['вытяжк'], 6000, 'за услугу')]),
    ('timur-a', 'Тимур', 'Абенов', 'Алматы', 7,
     'Обслуживание кондиционеров и очистителей воздуха.',
     [(['кондиционер'], 12000, 'за услугу'), (['очистител'], 6000, 'за услугу')]),
    ('bauyrzhan-zh', 'Бауыржан', 'Жумабеков', 'Алматы', 12,
     'Отделочные работы: покраска, плитка, стеновые панели.',
     [(['покраска'], 2500, 'за м²'), (['плитк'], 4000, 'за услугу'), (['стеновых панелей'], 3500, 'за м²')]),
    ('nursultan-i', 'Нурсултан', 'Искаков', 'Астана', 10,
     'Сантехника и электрика: от замены смесителя до установки светильников.',
     [(['смесител'], 5000, 'за услугу'), (['розетки', 'выключател'], 3000, 'за услугу'), (['светильник'], 4500, 'за услугу')]),
    ('aliya-m', 'Алия', 'Мухамеджанова', 'Астана', 3,
     'Аккуратная уборка квартир после ремонта и генеральная уборка.',
     [(['генеральная уборка'], 20000, 'за услугу'), (['мягкой мебели'], 8000, 'за услугу')]),
    ('daniyar-s', 'Данияр', 'Сарсенов', 'Астана', 6,
     'Двери и замки, сборка мебели, мелкий ремонт.',
     [(['замка', 'замок'], 5000, 'за услугу'), (['сборка корпусной'], 7000, 'за услугу'), (['стены'], 5000, 'за услугу')]),
    ('gulnar-e', 'Гульнар', 'Ержанова', 'Астана', 5,
     'Диагностика и ремонт бытовой техники и электроники.',
     [(['телевизор'], 5000, 'за услугу'), (['ноутбук'], 5000, 'за услугу'), (['диагностика плиты'], 5000, 'за услугу')]),
]


# Stock photos (Pexels License, see assets/photos/CREDITS.md) shown as the
# showcase specialists' portfolio. They go away with --remove.
PHOTOS_DIR = Path(__file__).resolve().parent.parent.parent / 'showcase_photos'
PORTFOLIO = {
    'aigerim-n': [('cleaning', 'Генеральная уборка квартиры'), ('kitchen_cleaning', 'Уборка кухни'), ('deep_cleaning', 'Чистка мягкой мебели')],
    'erlan-s': [('electrical', 'Монтаж освещения'), ('sockets_switches', 'Замена розеток')],
    'marat-k': [('plumbing', 'Замена труб отопления'), ('tap_repair', 'Установка смесителя'), ('water_heater', 'Подключение водонагревателя')],
    'dana-t': [('furniture_assembly', 'Сборка шкафа'), ('handyman', 'Навеска полок')],
    'askar-b': [('appliance_repair', 'Ремонт стиральной машины'), ('fridge_repair', 'Ремонт холодильника')],
    'saltanat-o': [('cleaning', 'Уборка квартиры'), ('kitchen_cleaning', 'Чистка кухни и вытяжки')],
    'timur-a': [('air_conditioning', 'Чистка кондиционера')],
    'bauyrzhan-zh': [('painting', 'Покраска стен'), ('flooring_tiles', 'Укладка плитки'), ('renovation', 'Отделка комнаты')],
    'nursultan-i': [('tap_repair', 'Замена смесителя'), ('electrical', 'Установка светильников')],
    'aliya-m': [('deep_cleaning', 'Уборка после ремонта'), ('cleaning', 'Генеральная уборка')],
    'daniyar-s': [('windows_doors', 'Установка замка'), ('furniture_assembly', 'Сборка мебели')],
    'gulnar-e': [('tv_electronics', 'Ремонт телевизора'), ('computer_repair', 'Ремонт ноутбука')],
}


def find_service(keywords):
    # Matched in Python: SQLite's icontains ignores case only for ASCII.
    for service in Service.objects.filter(is_active=True).order_by('id'):
        name = service.name.lower()
        if any(k in name for k in keywords):
            return service
    return None


class Command(BaseCommand):
    help = 'Add (or with --remove delete) pre-launch showcase specialists.'

    def add_arguments(self, parser):
        parser.add_argument('--remove', action='store_true')
        parser.add_argument('--dry-run', action='store_true')
        parser.add_argument('--phones', action='store_true',
                            help='Only set demo Kazakhstan phone numbers on existing showcase accounts.')
        parser.add_argument('--portfolio', action='store_true',
                            help='Only add work photos to showcase specialists that have none.')

    @transaction.atomic
    def handle(self, *args, remove=False, dry_run=False, phones=False, portfolio=False, **options):
        User = get_user_model()
        existing = User.objects.filter(email__endswith='@' + DOMAIN)
        if portfolio:
            n = 0
            for user in existing.order_by('email'):
                slug = user.email.split('@')[0]
                profile = getattr(user, 'provider_profile', None)
                photos = PORTFOLIO.get(slug, [])
                if profile is None or not photos or profile.portfolio_items.exists():
                    continue
                self.stdout.write(f'{user.email}: {len(photos)} photos')
                if dry_run:
                    continue
                for name, caption in reversed(photos):  # newest first in the app
                    with open(PHOTOS_DIR / f'{name}.jpg', 'rb') as f:
                        item = ProviderPortfolioItem(provider=profile, caption=caption)
                        item.image.save(f'showcase-{slug}-{name}.jpg', File(f), save=True)
                    n += 1
            self.stdout.write(f'{"Would add photos" if dry_run else f"Added {n} photos"}.')
            return
        if phones:
            # Demo numbers in the +7 700 000 00 xx block, one per account,
            # in a stable order so re-running gives the same result.
            n = 0
            for i, user in enumerate(existing.order_by('email'), start=1):
                number = f'+7 700 000 00 {i:02d}'
                self.stdout.write(f'{user.email}: {number}')
                if not dry_run:
                    user.phone = number
                    user.save(update_fields=['phone'])
                n += 1
            self.stdout.write(f'{"Would set" if dry_run else "Set"} {n} demo phones.')
            return
        if remove:
            n = existing.count()
            if not dry_run:
                for item in ProviderPortfolioItem.objects.filter(provider__user__in=existing):
                    item.image.delete(save=False)
                existing.delete()  # cascades to profiles, offers and portfolio rows
            self.stdout.write(f'{"Would remove" if dry_run else "Removed"} {n} showcase accounts.')
            return

        rnd = random.Random(42)
        made = 0
        for slug, first, last, city, years, about, offers in PROS:
            matched = [(find_service(k), price, unit) for k, price, unit in offers]
            matched = [m for m in matched if m[0] is not None]
            names = ', '.join(s.name for s, _, _ in matched) or '— no matching services'
            self.stdout.write(f'{first} {last} ({city}): {names}')
            if dry_run or not matched:
                continue
            email = f'{slug}@{DOMAIN}'
            user, _ = User.objects.get_or_create(email=email, defaults={
                'username': f'showcase-{slug}', 'first_name': first, 'last_name': last,
                'active_role': 'provider', 'is_provider': True, 'is_customer': True,
            })
            user.set_unusable_password()
            user.save()
            CustomerProfile.objects.get_or_create(user=user, defaults={'city': city})
            lat, lng = CITIES[city]
            profile, _ = ProviderProfile.objects.update_or_create(user=user, defaults={
                'display_name': f'{first} {last}',
                'description': about,
                'experience_years': years,
                'city': city,
                'latitude': lat + rnd.uniform(-0.03, 0.03),
                'longitude': lng + rnd.uniform(-0.04, 0.04),
                'is_available': True,
            })
            for service, price, unit in matched:
                ProviderService.objects.update_or_create(provider=profile, service=service, defaults={
                    'price': price, 'pricing_type': ProviderService.PRICE_FIXED,
                    'price_unit': unit, 'is_active': True,
                })
            made += 1
        if dry_run:
            transaction.set_rollback(True)
        self.stdout.write(f'{"Planned" if dry_run else "Saved"} {made if not dry_run else len(PROS)} showcase specialists.')
