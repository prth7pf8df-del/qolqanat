from django.core.management.base import BaseCommand
from django.contrib.auth import get_user_model
from accounts.models import CustomerProfile, ProviderProfile
from catalog.models import Category, Service, ProviderService


class Command(BaseCommand):
    help = 'Seed demo data for Qolqanat'

    def handle(self, *args, **options):
        User = get_user_model()

        # Categories & services
        data = [
            ('cleaning', 'Уборка', 'cleaning_services', [
                ('general-cleaning', 'Генеральная уборка', 8000, 'за услугу'),
                ('wet-cleaning', 'Влажная уборка', 5000, 'за услугу'),
                ('window-cleaning', 'Мытьё окон', 4000, 'за услугу'),
            ]),
            ('electrician', 'Электрика', 'electrical_services', [
                ('socket-install', 'Установка розетки', 2500, 'за шт.'),
                ('wiring-repair', 'Ремонт проводки', 7000, 'за услугу'),
                ('lamp-install', 'Установка люстры', 3500, 'за шт.'),
            ]),
            ('plumbing', 'Сантехника', 'plumbing', [
                ('pipe-repair', 'Ремонт труб', 6000, 'за услугу'),
                ('faucet-install', 'Установка смесителя', 4000, 'за шт.'),
                ('drain-clean', 'Прочистка засора', 5000, 'за услугу'),
            ]),
            ('handyman', 'Мастер на час', 'handyman', [
                ('shelf-install', 'Установка полки', 3000, 'за шт.'),
                ('tv-mount', 'Установка телевизора', 5000, 'за услугу'),
                ('minor-repair', 'Мелкий ремонт', 3500, 'за час'),
            ]),
            ('furniture', 'Сборка мебели', 'chair', [
                ('wardrobe-assembly', 'Сборка шкафа', 10000, 'за шт.'),
                ('bed-assembly', 'Сборка кровати', 8000, 'за шт.'),
                ('kitchen-assembly', 'Сборка кухни', 20000, 'за услугу'),
            ]),
            ('repair', 'Ремонт техники', 'build', [
                ('washer-repair', 'Ремонт стиральной машины', 9000, 'за услугу'),
                ('fridge-repair', 'Ремонт холодильника', 10000, 'за услугу'),
                ('ac-service', 'Обслуживание кондиционера', 7000, 'за услугу'),
            ]),
        ]

        categories = {}
        for i, (slug, name, icon, services) in enumerate(data):
            cat, _ = Category.objects.update_or_create(slug=slug, defaults={'name': name, 'icon': icon, 'order': i})
            categories[slug] = cat
            for s_slug, s_name, price, unit in services:
                Service.objects.update_or_create(category=cat, slug=s_slug, defaults={
                    'name': s_name, 'base_price': price, 'price_unit': unit, 'description': f'{s_name} от проверенных специалистов.'
                })

        # Demo provider
        prov_user, created = User.objects.get_or_create(email='provider@qolqanat.kz', defaults={
            'username': 'provider1', 'first_name': 'Айдар', 'last_name': 'Сериков', 'phone': '+77001234567',
            'active_role': 'provider', 'is_provider': True, 'is_customer': True,
        })
        if created:
            prov_user.set_password('Provider123!')
            prov_user.save()
        CustomerProfile.objects.get_or_create(user=prov_user)
        provider, _ = ProviderProfile.objects.update_or_create(user=prov_user, defaults={
            'display_name': 'Айдар Сериков',
            'description': 'Опытный мастер по электрике и мелкому ремонту. Работаю аккуратно и в срок.',
            'experience_years': 6,
            'city': 'Кызылорда',
            'address': 'ул. Айтеке би, 25',
            'latitude': 44.8488,
            'longitude': 65.4823,
            'is_available': True,
        })

        # Demo provider 2
        prov2, created2 = User.objects.get_or_create(email='plumber@qolqanat.kz', defaults={
            'username': 'provider2', 'first_name': 'Нурлан', 'last_name': 'Ахметов', 'phone': '+77007654321',
            'active_role': 'provider', 'is_provider': True, 'is_customer': True,
        })
        if created2:
            prov2.set_password('Provider123!')
            prov2.save()
        CustomerProfile.objects.get_or_create(user=prov2)
        provider2, _ = ProviderProfile.objects.update_or_create(user=prov2, defaults={
            'display_name': 'Нурлан Ахметов',
            'description': 'Сантехник с 10-летним опытом. Быстро устраняю протечки и засоры.',
            'experience_years': 10,
            'city': 'Кызылорда',
            'address': 'пр. Абая, 10',
            'latitude': 44.8520,
            'longitude': 65.4900,
            'is_available': True,
        })

        # Demo customer
        cust, created3 = User.objects.get_or_create(email='customer@qolqanat.kz', defaults={
            'username': 'customer1', 'first_name': 'Алия', 'last_name': 'Канатова', 'phone': '+77005551234',
            'active_role': 'customer', 'is_customer': True, 'is_provider': False,
        })
        if created3:
            cust.set_password('Customer123!')
            cust.save()
        CustomerProfile.objects.get_or_create(user=cust, defaults={'city': 'Кызылорда', 'default_address': 'ул. Гоголя, 15'})

        # Attach services to providers
        electrician = categories['electrician']
        plumbing = categories['plumbing']
        handyman = categories['handyman']
        for svc in Service.objects.filter(category__in=[electrician, handyman]):
            ProviderService.objects.update_or_create(provider=provider, service=svc, defaults={
                'price': svc.base_price, 'price_unit': svc.price_unit, 'is_active': True
            })
        for svc in Service.objects.filter(category__in=[plumbing]):
            ProviderService.objects.update_or_create(provider=provider2, service=svc, defaults={
                'price': svc.base_price, 'price_unit': svc.price_unit, 'is_active': True
            })

        self.stdout.write(self.style.SUCCESS('Demo data seeded.'))
        self.stdout.write('Provider login: provider@qolqanat.kz / Provider123!')
        self.stdout.write('Provider2 login: plumber@qolqanat.kz / Provider123!')
        self.stdout.write('Customer login: customer@qolqanat.kz / Customer123!')
