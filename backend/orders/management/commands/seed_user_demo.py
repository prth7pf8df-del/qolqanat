"""Fills one existing customer account with demo history, so every feature
of the app can be shown on it.

    python manage.py seed_user_demo --email someone@example.com            # add
    python manage.py seed_user_demo --email someone@example.com --dry-run  # plan only
    python manage.py seed_user_demo --email someone@example.com --remove   # delete it
    python manage.py seed_user_demo --from-env   # emails from DEMO_SEED_EMAILS, e.g. before the server starts

--from-env never fails a deploy: with DEMO_SEED_EMAILS unset it does nothing,
and an unknown email or any error is only reported.

What it adds for that user (all in Kyzylorda, dated in the past):
  * completed orders with a full status history, a chat with the specialist,
    a paid receipt (card or cash) and a review with before/after photos;
  * one order in progress and one accepted for an upcoming date;
  * AI photo analyses (with a photo) linked to the orders they led to,
    an AI assistant chat, and AI price estimates;
  * a saved test card, a default address and notifications.

Specialists are the showcase ones from seed_showcase_providers (run that
first); any other specialist offering a matching service is used otherwise.
Every row it makes carries a demo-seed marker, so --remove deletes exactly
what it added and nothing else. Running it twice does not add duplicates.
"""
import os
from datetime import date, datetime, time, timedelta
from decimal import Decimal
from pathlib import Path

from django.contrib.auth import get_user_model
from django.core.files import File
from django.core.management.base import BaseCommand, CommandError
from django.db import transaction
from django.db.models import Avg, Count
from django.utils import timezone

from accounts.models import CustomerProfile, ProviderProfile
from ai_assistant.models import AssistantConversation, AssistantMessage, PriceEstimate, ProblemAnalysis
from catalog.models import Address, Category, ProviderService, Service
from chatapp.models import Conversation, Message
from notifications.models import Notification
from orders.models import Order, OrderStatusHistory
from payments.models import Payment, SavedCard
from reviews.models import Review, ReviewPhoto

MARK = 'demo-seed'
PHOTOS = Path(__file__).resolve().parents[3] / 'accounts' / 'showcase_photos'
FEE_RATE = Decimal('0.10')
DISCLAIMER = ('Это предварительная оценка по фото. Точную причину определит специалист на месте. '
              'При запахе газа, искрах или риске затопления сразу обратитесь в аварийную службу.')

# Each scenario becomes one order. Keys:
#   pro: showcase specialist slug, keywords: words to find the service by name,
#   days_ago: when it was created, status, price, pay: card / cash / None,
#   rating + review, photos: (before, after), chat: [(who, text)], analysis, estimate.
SCENARIOS = [
    {
        'key': 'leak',
        'pro': 'marat-k', 'keywords': ['протечк', 'смесител'],
        'days_ago': 41, 'status': Order.STATUS_COMPLETED, 'price': 6500, 'pay': 'card',
        'description': 'Под раковиной на кухне капает вода, шкафчик уже намок.',
        'analysis': {
            'photo': 'tap_repair', 'text': 'Под раковиной капает, что это может быть?',
            'detected_object': 'Кухонный смеситель и сифон под мойкой',
            'possible_problem': 'Протечка в соединении гибкой подводки смесителя',
            'possible_causes': ['Износ прокладки на гибкой подводке', 'Ослабла гайка соединения', 'Трещина в корпусе сифона'],
            'category_slug': 'plumbing', 'category': 'Сантехника',
            'skills': ['Замена гибкой подводки', 'Герметизация соединений'],
            'urgency': 'high', 'confidence': 0.86,
            'safe': ['Перекройте кран холодной и горячей воды под мойкой', 'Подставьте ёмкость и вытрите воду', 'Не затягивайте гайки с силой, чтобы не сорвать резьбу'],
            'questions': ['Капает постоянно или только когда открыт кран?', 'Сколько лет смесителю?'],
        },
        'chat': [
            ('c', 'Здравствуйте! Под раковиной капает, приложила анализ фото к заказу.'),
            ('p', 'Здравствуйте, Үміт! Посмотрел фото, похоже на подводку. Перекройте, пожалуйста, воду под мойкой.'),
            ('c', 'Перекрыла. Сможете сегодня после 18:00?'),
            ('p', 'Да, буду в 18:30. Подводку возьму с собой, 40 см подойдёт.'),
            ('p', 'Подъехал, поднимаюсь.'),
            ('p', 'Готово: заменил обе подводки и прокладку сифона. Проверили 15 минут, сухо.'),
            ('c', 'Спасибо большое, всё отлично! Оплатила картой.'),
        ],
        'rating': 5, 'review': 'Марат приехал вовремя, быстро нашёл причину и всё убрал за собой. Цена как договаривались.',
        'photos': ('tap_repair', 'plumbing'),
    },
    {
        'key': 'socket',
        'pro': 'erlan-s', 'keywords': ['розетки', 'выключател'],
        'days_ago': 27, 'status': Order.STATUS_COMPLETED, 'price': 5000, 'pay': 'cash',
        'description': 'В спальне розетка искрит и нагревается, нужно заменить две розетки.',
        'emergency': True,
        'analysis': {
            'photo': 'sockets_switches', 'text': 'Розетка потемнела и иногда искрит',
            'detected_object': 'Настенная электрическая розетка',
            'possible_problem': 'Перегрев контактов розетки',
            'possible_causes': ['Ослабленные контакты проводов', 'Перегрузка мощными приборами', 'Изношенная розетка'],
            'category_slug': 'electrical', 'category': 'Электрика',
            'skills': ['Замена розеток', 'Проверка проводки'],
            'urgency': 'emergency', 'confidence': 0.91,
            'safe': ['Не пользуйтесь этой розеткой', 'Отключите автомат этой комнаты в щитке', 'Не трогайте потемневшие места руками'],
            'questions': ['Есть ли запах гари?', 'Какие приборы были включены в розетку?'],
        },
        'chat': [
            ('c', 'Здравствуйте, розетка искрит, это срочно?'),
            ('p', 'Здравствуйте! Да, отключите автомат спальни и не пользуйтесь ею. Приеду через час.'),
            ('c', 'Отключила, жду.'),
            ('p', 'Заменил две розетки, подтянул контакты в соседней коробке. Проводка в порядке.'),
            ('p', 'Оплату можно наличными, чек будет в приложении.'),
            ('c', 'Отдала наличными, спасибо!'),
        ],
        'rating': 5, 'review': 'Приехал за час, всё объяснил. Теперь спокойна за проводку.',
        'photos': ('sockets_switches', 'electrical'),
    },
    {
        'key': 'cleaning',
        'pro': 'aigerim-n', 'keywords': ['генеральная уборка'],
        'days_ago': 16, 'status': Order.STATUS_COMPLETED, 'price': 21000, 'pay': 'card',
        'description': 'Генеральная уборка трёхкомнатной квартиры, 75 м², мытьё окон изнутри.',
        'estimate': {'area': 75, 'min': 18000, 'max': 24000, 'labor': 17000, 'materials': 2500, 'extra': 1500,
                     'factors': ['Площадь 75 м²', 'Мытьё окон изнутри', 'Свои средства и инвентарь мастера'],
                     'inspection': False, 'orders': 34, 'providers': 6},
        'chat': [
            ('c', 'Добрый день! AI оценил уборку в 18–24 тыс. Вам удобно в субботу в 10:00?'),
            ('p', 'Здравствуйте! Да, суббота 10:00 подходит. Средства и пылесос возьму свои.'),
            ('c', 'Отлично, окна тоже нужно помыть изнутри.'),
            ('p', 'Хорошо, итоговая цена 21 000 ₸ с окнами.'),
            ('p', 'Закончила! Отправила фото результата в отзыв, если захотите.'),
            ('c', 'Квартира блестит, спасибо!'),
        ],
        'rating': 4, 'review': 'Очень чисто, но задержалась на полчаса. В целом рекомендую.',
        'photos': ('cleaning', 'deep_cleaning'),
    },
    {
        'key': 'furniture',
        'pro': 'dana-t', 'keywords': ['сборка корпусной'],
        'days_ago': 8, 'status': Order.STATUS_COMPLETED, 'price': 7500, 'pay': 'card',
        'description': 'Собрать шкаф-купе 180 см и повесить две полки в детской.',
        'chat': [
            ('c', 'Здравствуйте! Шкаф уже привезли, коробок 6 штук.'),
            ('p', 'Здравствуйте! Приеду в четверг в 15:00, займёт около 3 часов.'),
            ('p', 'Шкаф собран, полки повешены на анкеры, выдержат до 20 кг.'),
            ('c', 'Супер, всё ровно. Спасибо!'),
        ],
        'rating': 5, 'review': 'Аккуратно собрала шкаф и вынесла упаковку. Буду обращаться ещё.',
        'photos': ('furniture_assembly', 'handyman'),
    },
    {
        'key': 'kitchen',
        'pro': 'aigerim-n', 'keywords': ['уборка кухни'],
        'days_ago': 2, 'status': Order.STATUS_IN_PROGRESS, 'price': 9000, 'pay': None,
        'description': 'Уборка кухни: плита, вытяжка, фасады шкафов.',
        'chat': [
            ('c', 'Айгерим, здравствуйте! Можно снова к вам, теперь только кухня?'),
            ('p', 'Здравствуйте, конечно! Уже начала, вытяжку замочила.'),
        ],
    },
    {
        'key': 'heater',
        'pro': 'marat-k', 'keywords': ['водонагревател'],
        'days_ago': 1, 'status': Order.STATUS_ACCEPTED, 'price': 7000, 'pay': None, 'in_days': 3,
        'description': 'Обслуживание водонагревателя на 80 л: чистка от накипи, замена анода.',
        'estimate': {'area': None, 'min': 6000, 'max': 9500, 'labor': 6000, 'materials': 2500, 'extra': 0,
                     'factors': ['Объём бака 80 л', 'Замена магниевого анода', 'Для точной цены может потребоваться осмотр специалиста.'],
                     'inspection': True, 'orders': 12, 'providers': 3},
        'chat': [
            ('c', 'Марат, здравствуйте! Нужно почистить водонагреватель.'),
            ('p', 'Здравствуйте! Принял заказ, буду в среду в 11:00. Анод привезу.'),
        ],
    },
]

PRICE_ONLY = [  # price estimates that did not turn into orders
    {'keywords': ['покраска'], 'description': 'Покраска стен в зале, 40 м²', 'area': 40, 'min': 90000, 'max': 120000,
     'labor': 80000, 'materials': 30000, 'extra': 5000, 'factors': ['Площадь 40 м²', 'Подготовка стен и грунтовка', 'Краска мастера'],
     'inspection': False, 'orders': 9, 'providers': 4},
    {'keywords': ['кондиционер'], 'description': 'Чистка кондиционера в спальне', 'area': None, 'min': 10000, 'max': 14000,
     'labor': 10000, 'materials': 1500, 'extra': 0, 'factors': ['Сплит-система до 12 000 BTU', 'Антибактериальная обработка'],
     'inspection': False, 'orders': 15, 'providers': 3},
]

ASSISTANT_CHAT = [
    ('user', 'Как часто нужно чистить кондиционер?'),
    ('assistant', 'Фильтры внутреннего блока лучше промывать раз в 2–4 недели в сезон, а полную чистку с антибактериальной '
                  'обработкой делать 1–2 раза в год, обычно весной перед жарой. Если появился неприятный запах или '
                  'кондиционер стал хуже охлаждать, чистку стоит сделать раньше.'),
    ('user', 'А сколько это стоит в Кызылорде?'),
    ('assistant', 'Обычно 10 000–14 000 ₸ за один внутренний блок. Могу подобрать специалиста или сделать точную оценку цены.'),
]


def at(days_ago, hour, minute=0):
    day = timezone.localdate() - timedelta(days=days_ago)
    return timezone.make_aware(datetime.combine(day, time(hour, minute)))


def find_service(keywords):
    for service in Service.objects.filter(is_active=True).select_related('category').order_by('id'):
        if any(k in service.name.lower() for k in keywords):
            return service
    return None


def find_pro(slug, service, user):
    pro = ProviderProfile.objects.filter(user__email=f'{slug}@showcase.qolqanat.invalid').first()
    if pro:
        return pro
    return (ProviderProfile.objects.filter(services__service=service).exclude(user=user)
            .order_by('-rating_avg', 'id').first())


def demo_orders(user):
    return Order.objects.filter(customer=user, payment__idempotency_key__startswith=f'{MARK}:')


class Command(BaseCommand):
    help = 'Fill one customer account with demo orders, chats, receipts, AI analyses and price estimates.'

    def add_arguments(self, parser):
        parser.add_argument('--email')
        parser.add_argument('--from-env', action='store_true',
                            help='Seed each comma-separated email in DEMO_SEED_EMAILS; never fails.')
        parser.add_argument('--remove', action='store_true')
        parser.add_argument('--dry-run', action='store_true')

    def handle(self, *args, email=None, from_env=False, remove=False, dry_run=False, **options):
        if from_env:
            emails = [e.strip() for e in os.getenv('DEMO_SEED_EMAILS', '').split(',') if e.strip()]
            for e in emails:
                try:
                    self.run(e, remove, dry_run)
                except Exception as exc:  # a demo seed must never block a deploy
                    self.stderr.write(f'demo seed for {e} skipped: {exc}')
            return
        if not email:
            raise CommandError('Pass --email or --from-env.')
        self.run(email, remove, dry_run)

    @transaction.atomic
    def run(self, email, remove, dry_run):
        user = get_user_model().objects.filter(email__iexact=email.strip()).first()
        if user is None:
            raise CommandError(f'No user with email {email}. Ask them to sign in to the app once first.')
        self.user = user
        if remove:
            self.remove(dry_run)
        else:
            self.add()
        if dry_run:
            transaction.set_rollback(True)
            self.stdout.write('Dry run: nothing was saved.')

    # ---- removal --------------------------------------------------------
    def remove(self, dry_run):
        user = self.user
        orders = list(demo_orders(user))
        pros = {o.provider_id for o in orders}
        analyses = ProblemAnalysis.objects.filter(user=user, raw_response__demo_seed=True)
        convs = AssistantConversation.objects.filter(user=user, messages__structured_data__demo_seed=True).distinct()
        counts = {
            'orders': len(orders),
            'AI analyses': analyses.count(),
            'AI chats': convs.count(),
            'price estimates': PriceEstimate.objects.filter(user=user, raw_breakdown__demo_seed=True).count(),
            'notifications': Notification.objects.filter(user=user, data__demo_seed=True).count(),
        }
        if not dry_run:
            for review in Review.objects.filter(order__in=orders):
                for photo in review.photos.all():
                    photo.image.delete(save=False)
            for a in analyses:
                if a.image:
                    a.image.delete(save=False)
            Order.objects.filter(id__in=[o.id for o in orders]).delete()
            analyses.delete()
            AssistantConversation.objects.filter(id__in=list(convs.values_list('id', flat=True))).delete()
            PriceEstimate.objects.filter(user=user, raw_breakdown__demo_seed=True).delete()
            Notification.objects.filter(user=user, data__demo_seed=True).delete()
            SavedCard.objects.filter(user=user, token=f'{MARK}-card').delete()
            Address.objects.filter(user=user, comment=f'[{MARK}]').delete()
            self.refresh_stats(pros)
        self.stdout.write(f'{"Would remove" if dry_run else "Removed"}: ' + ', '.join(f'{v} {k}' for k, v in counts.items()))

    # ---- adding ---------------------------------------------------------
    def add(self):
        user = self.user
        if demo_orders(user).exists():
            self.stdout.write(f'{user.email} already has demo data. Run with --remove first to recreate it.')
            return
        user.is_customer = True
        user.save(update_fields=['is_customer'])
        CustomerProfile.objects.get_or_create(user=user, defaults={'city': 'Кызылорда'})
        self.name = user.first_name or 'Клиент'

        self.address = Address.objects.filter(user=user, is_default=True).first()
        if self.address is None:
            self.address = Address.objects.create(
                user=user, label='Дом', city='Кызылорда', street='проспект Абая, 52', apartment='17',
                entrance='2', floor='4', latitude=44.8452, longitude=65.5091,
                is_default=not Address.objects.filter(user=user).exists(), comment=f'[{MARK}]',
            )
        self.card = SavedCard.objects.filter(user=user, is_default=True).first()
        if self.card is None:
            self.card = SavedCard.objects.create(
                user=user, provider='test', token=f'{MARK}-card', bank='kaspi', brand='visa',
                last4='4242', exp_month=8, exp_year=2029, is_test=True,
                is_default=not SavedCard.objects.filter(user=user).exists(),
            )

        pros = set()
        for sc in SCENARIOS:
            service = find_service(sc['keywords'])
            pro = find_pro(sc['pro'], service, user) if service else None
            if service is None or pro is None:
                self.stdout.write(self.style.WARNING(f'skip {sc["key"]}: no service or specialist found'))
                continue
            self.make_order(sc, service, pro)
            pros.add(pro.id)
            self.stdout.write(f'order {sc["key"]}: {service.name} · {pro.display_name} · {sc["status"]}')

        for i, pe in enumerate(PRICE_ONLY):
            service = find_service(pe['keywords'])
            if service:
                self.make_estimate(pe, service, at(20 - i * 7, 12))
                self.stdout.write(f'price estimate: {service.name}')

        conv = AssistantConversation.objects.create(user=user, title='Как часто нужно чистить кондиционер?', language='ru')
        for n, (role, text) in enumerate(ASSISTANT_CHAT):
            m = AssistantMessage.objects.create(conversation=conv, role=role, content=text,
                                                structured_data={'demo_seed': True})
            AssistantMessage.objects.filter(id=m.id).update(created_at=at(12, 21, n))
        AssistantConversation.objects.filter(id=conv.id).update(created_at=at(12, 21), updated_at=at(12, 21, 3))

        self.refresh_stats(pros)
        self.stdout.write(self.style.SUCCESS(f'Demo data added for {user.email}.'))

    def make_order(self, sc, service, pro):
        user, d = self.user, sc['days_ago']
        created = at(d, 10, 15)
        offer = ProviderService.objects.filter(provider=pro, service=service).first()
        when = timezone.localdate() + timedelta(days=sc['in_days']) if sc.get('in_days') else timezone.localdate() - timedelta(days=d)

        analysis = None
        if sc.get('analysis'):
            analysis = self.make_analysis(sc['analysis'], at(d, 9, 40))
        if sc.get('estimate'):
            self.make_estimate(sc['estimate'], service, at(d, 9, 50), description=sc['description'])

        order = Order.objects.create(
            customer=user, provider=pro, service=service, provider_service=offer, address=self.address,
            address_text=f'{self.address.city}, {self.address.street}, кв. {self.address.apartment}',
            description=sc['description'], scheduled_date=when, scheduled_time=time(18, 30) if sc['key'] == 'leak' else time(11, 0),
            price=Decimal(sc['price']), status=sc['status'], ai_analysis=analysis,
            is_emergency=sc.get('emergency', False),
        )
        if analysis:
            analysis.order = order
            analysis.save(update_fields=['order'])

        # status history, as the app records it
        steps = [('', Order.STATUS_PENDING, user, 'Заказ создан', 0)]
        flow = {Order.STATUS_ACCEPTED: 1, Order.STATUS_IN_PROGRESS: 2, Order.STATUS_COMPLETED: 3}[sc['status']]
        if flow >= 1:
            steps.append((Order.STATUS_PENDING, Order.STATUS_ACCEPTED, pro.user, '', 20))
        if flow >= 2:
            steps.append((Order.STATUS_ACCEPTED, Order.STATUS_IN_PROGRESS, pro.user, '', 60 * 7 if flow == 3 else 90))
        if flow >= 3:
            steps.append((Order.STATUS_IN_PROGRESS, Order.STATUS_COMPLETED, pro.user, 'Работа выполнена', 60 * 9))
        for old, new, who, note, minutes in steps:
            h = OrderStatusHistory.objects.create(order=order, old_status=old, new_status=new, changed_by=who, note=note)
            OrderStatusHistory.objects.filter(id=h.id).update(created_at=created + timedelta(minutes=minutes))
        last = created + timedelta(minutes=steps[-1][4])
        Order.objects.filter(id=order.id).update(created_at=created, updated_at=last)

        # chat
        conv = Conversation.objects.create(order=order, customer=user, provider=pro)
        n = len(sc['chat'])
        span = max(steps[-1][4], 30)
        for i, (who, text) in enumerate(sc['chat']):
            ts = created + timedelta(minutes=5 + span * i / max(n - 1, 1))
            m = Message.objects.create(conversation=conv, sender=user if who == 'c' else pro.user, text=text, is_read=True)
            Message.objects.filter(id=m.id).update(created_at=ts)
        Conversation.objects.filter(id=conv.id).update(created_at=created, updated_at=ts)
        if sc['status'] != Order.STATUS_COMPLETED and sc['chat'][-1][0] == 'p':
            Message.objects.filter(id=m.id).update(is_read=False)  # a fresh reply waits unread

        # receipt
        amount = Decimal(sc['price'])
        fee = (amount * FEE_RATE).quantize(Decimal('1'))
        paid = sc['pay'] is not None
        method = Payment.METHOD_CASH if sc['pay'] == 'cash' else Payment.METHOD_CARD_TEST
        pay = Payment.objects.create(
            order=order, user=user, amount=amount, platform_fee=fee, provider_amount=amount - fee,
            method=method, card=self.card if paid and method == Payment.METHOD_CARD_TEST else None,
            provider='test', provider_payment_id=f'{MARK}-{order.id}', idempotency_key=f'{MARK}:{user.id}:{sc["key"]}',
            status=Payment.STATUS_PAID if paid else Payment.STATUS_PENDING, is_test=True, webhook_verified=paid,
            raw_provider_payload={'demo_seed': True},
            note='Оплачено наличными специалисту.' if method == Payment.METHOD_CASH else Payment._meta.get_field('note').default,
        )
        Payment.objects.filter(id=pay.id).update(created_at=last, updated_at=last + timedelta(minutes=10 if paid else 0))

        # review with before/after photos
        if sc.get('rating'):
            review = Review.objects.create(order=order, customer=user, provider=pro, rating=sc['rating'], text=sc['review'])
            Review.objects.filter(id=review.id).update(created_at=last + timedelta(hours=1))
            for kind, photo in zip((ReviewPhoto.KIND_BEFORE, ReviewPhoto.KIND_AFTER), sc['photos']):
                with open(PHOTOS / f'{photo}.jpg', 'rb') as f:
                    rp = ReviewPhoto(review=review, kind=kind)
                    rp.image.save(f'{MARK}-{order.id}-{kind}.jpg', File(f), save=True)

        # notifications the app would have sent
        notes = [('Заказ принят', f'Специалист принял заказ #{order.id}.', 'order_accepted', 1)]
        if flow >= 2:
            notes.append(('Заказ в работе', f'Специалист начал выполнение заказа #{order.id}.', 'order_in_progress', 2))
        if flow >= 3:
            notes.append(('Заказ завершён', f'Заказ #{order.id} завершён. Оставьте отзыв.', 'order_completed', 3))
        notes.append(('Новое сообщение', sc['chat'][-1][1][:80] if sc['chat'][-1][0] == 'p' else sc['chat'][-2][1][:80],
                      'new_message', len(steps) - 1))
        recent = d <= 2
        for title, body, kind, step in notes:
            nt = Notification.objects.create(
                user=user, title=title, body=body, type=kind, is_read=not recent,
                data={'order_id': order.id, 'conversation_id': conv.id, 'demo_seed': True},
            )
            Notification.objects.filter(id=nt.id).update(created_at=created + timedelta(minutes=steps[min(step, len(steps) - 1)][4] + 1))

    def make_analysis(self, a, when):
        user = self.user
        category = Category.objects.filter(slug=a['category_slug']).first()
        slug = category.slug if category else ''
        ai = {
            'reply': a['possible_problem'],
            'detected_object': a['detected_object'], 'possible_problem': a['possible_problem'],
            'possible_causes': a['possible_causes'], 'recommended_category': category.name if category else '',
            'recommended_category_slug': slug, 'required_skills': a['skills'], 'urgency': a['urgency'],
            'safe_initial_actions': a['safe'], 'additional_questions': a['questions'],
            'confidence': a['confidence'], 'disclaimer': DISCLAIMER, 'demo_seed': True,
        }
        conv = AssistantConversation.objects.create(user=user, title=a['text'][:60], language='ru')
        m1 = AssistantMessage.objects.create(conversation=conv, role='user', content='[Фото проблемы]',
                                             structured_data={'demo_seed': True})
        m2 = AssistantMessage.objects.create(conversation=conv, role='assistant', content=a['possible_problem'], structured_data=ai)
        AssistantMessage.objects.filter(id=m1.id).update(created_at=when)
        AssistantMessage.objects.filter(id=m2.id).update(created_at=when + timedelta(seconds=12))
        AssistantConversation.objects.filter(id=conv.id).update(created_at=when, updated_at=when + timedelta(seconds=12))
        analysis = ProblemAnalysis(
            user=user, conversation=conv, input_text=a['text'], detected_object=a['detected_object'],
            possible_problem=a['possible_problem'], possible_causes=a['possible_causes'],
            recommended_category=ai['recommended_category'], recommended_category_slug=slug,
            required_skills=a['skills'], urgency=a['urgency'], safe_initial_actions=a['safe'],
            additional_questions=a['questions'], confidence=a['confidence'], disclaimer=DISCLAIMER, raw_response=ai,
        )
        with open(PHOTOS / f'{a["photo"]}.jpg', 'rb') as f:
            analysis.image.save(f'{MARK}-{user.id}-{a["photo"]}.jpg', File(f), save=True)
        ProblemAnalysis.objects.filter(id=analysis.id).update(created_at=when)
        self.stdout.write(f'AI photo analysis: {a["possible_problem"]}')
        return analysis

    def make_estimate(self, e, service, when, description=None):
        est = PriceEstimate.objects.create(
            user=self.user, category=service.category, service=service,
            description=description or e['description'], area_sqm=e.get('area'), region='Кызылорда',
            min_price=e['min'], max_price=e['max'], labor_cost=e['labor'], materials_cost=e['materials'],
            additional_costs=e['extra'], factors=e['factors'], needs_inspection=e['inspection'],
            is_preliminary=True, based_on_orders_count=e['orders'], based_on_providers_count=e['providers'],
            raw_breakdown={'demo_seed': True},
        )
        PriceEstimate.objects.filter(id=est.id).update(created_at=when)
        return est

    def refresh_stats(self, provider_ids):
        for pro in ProviderProfile.objects.filter(id__in=provider_ids):
            agg = pro.reviews.aggregate(avg=Avg('rating'), n=Count('id'))
            pro.rating_avg = round(agg['avg'] or 0, 2)
            pro.reviews_count = agg['n']
            pro.completed_orders_count = pro.orders.filter(status=Order.STATUS_COMPLETED).count()
            pro.save(update_fields=['rating_avg', 'reviews_count', 'completed_orders_count'])
