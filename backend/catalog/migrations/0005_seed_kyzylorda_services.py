from django.db import migrations


# Stable slugs keep this additive seed safe to retry and preserve existing rows.
ROOTS = {
    'electrical': ('Электрика', 'electrical_services', 'Электромонтаж и ремонт электрики.'),
    'plumbing': ('Сантехника', 'plumbing', 'Монтаж и ремонт сантехнических систем.'),
    'appliance-repair': ('Ремонт техники', 'build', 'Диагностика и ремонт бытовой техники.'),
    'handyman': ('Мелкий бытовой ремонт', 'handyman', 'Небольшие работы по дому и монтаж.'),
    'renovation': ('Отделочные работы', 'home_repair_service', 'Локальная отделка и ремонт поверхностей.'),
}

SUBCATEGORIES = {
    'electrical': [
        ('socket-switch', 'Розетки и выключатели'),
        ('lighting-installation', 'Освещение'),
        ('wiring-repair', 'Электропроводка'),
    ],
    'plumbing': [
        ('leak-repair', 'Устранение протечек'),
        ('faucet-installation', 'Смесители и сантехника'),
        ('drain-cleaning', 'Прочистка слива'),
    ],
    'appliance-repair': [
        ('washing-machine-repair', 'Ремонт стиральных машин'),
        ('refrigerator-repair', 'Ремонт холодильников'),
        ('dishwasher-repair', 'Ремонт посудомоечных машин'),
    ],
    'handyman': [
        ('furniture-assembly-home', 'Сборка мебели'),
        ('lock-and-hardware', 'Замки и дверная фурнитура'),
        ('fixtures-installation', 'Монтаж предметов интерьера'),
    ],
    'renovation': [
        ('wall-finishing', 'Подготовка и отделка стен'),
        ('tile-repair', 'Плитка и затирка'),
        ('floor-finishing', 'Локальный ремонт пола'),
    ],
}

SERVICES = {
    'socket-switch': [
        ('Установка или замена розетки', 'replace-socket', 'Монтаж или замена розетки/выключателя после проверки состояния проводки.'),
        ('Проверка неисправной розетки', 'inspect-socket', 'Диагностика розетки, которая искрит, нагревается или не работает.'),
    ],
    'lighting-installation': [
        ('Установка светильника', 'install-light-fixture', 'Монтаж потолочного или настенного светильника при наличии подходящего вывода.'),
        ('Ремонт освещения', 'repair-lighting', 'Поиск причины и ремонт неисправного освещения.'),
    ],
    'wiring-repair': [
        ('Диагностика электропроводки', 'inspect-wiring', 'Проверка участка электропроводки и определение объёма безопасного ремонта.'),
    ],
    'leak-repair': [
        ('Устранение протечки', 'repair-leak', 'Осмотр соединений и устранение локальной протечки при доступных коммуникациях.'),
        ('Замена сифона', 'replace-siphon', 'Демонтаж неисправного сифона и установка совместимой детали.'),
    ],
    'faucet-installation': [
        ('Установка смесителя', 'install-faucet', 'Демонтаж старого и установка совместимого смесителя.'),
        ('Ремонт бачка унитаза', 'repair-toilet-cistern', 'Диагностика и ремонт механизма набора или слива воды.'),
    ],
    'drain-cleaning': [
        ('Прочистка бытового слива', 'clear-drain', 'Механическая прочистка доступного слива раковины, ванны или душа.'),
    ],
    'washing-machine-repair': [
        ('Диагностика стиральной машины', 'diagnose-washing-machine', 'Проверка симптомов неисправности и согласование ремонта после диагностики.'),
    ],
    'refrigerator-repair': [
        ('Диагностика холодильника', 'diagnose-refrigerator', 'Проверка холодильника и согласование возможного ремонта после диагностики.'),
    ],
    'dishwasher-repair': [
        ('Диагностика посудомоечной машины', 'diagnose-dishwasher', 'Проверка посудомоечной машины и согласование ремонта после диагностики.'),
    ],
    'furniture-assembly-home': [
        ('Сборка корпусной мебели', 'assemble-furniture', 'Сборка мебели по инструкции производителя; сложность и комплектность уточняются.'),
        ('Крепление мебели к стене', 'secure-furniture', 'Безопасное крепление совместимой мебели к стене после оценки основания.'),
    ],
    'lock-and-hardware': [
        ('Замена дверной ручки или замка', 'replace-door-hardware', 'Замена совместимой ручки или замка; стоимость детали согласовывается отдельно.'),
    ],
    'fixtures-installation': [
        ('Монтаж карниза или полки', 'install-curtain-rail-shelf', 'Разметка и монтаж карниза или полки с учётом типа стены.'),
    ],
    'wall-finishing': [
        ('Локальный ремонт стены', 'repair-wall-finish', 'Подготовка и локальное восстановление повреждённого участка стены.'),
        ('Покраска помещения', 'paint-room', 'Подготовка и покраска поверхности; объём материалов и работ уточняется.'),
    ],
    'tile-repair': [
        ('Замена повреждённой плитки', 'replace-damaged-tile', 'Демонтаж и замена плитки при наличии подходящего материала.'),
        ('Обновление затирки', 'renew-grout', 'Удаление повреждённой затирки и заполнение швов подходящим составом.'),
    ],
    'floor-finishing': [
        ('Локальный ремонт напольного покрытия', 'repair-flooring', 'Оценка и локальный ремонт совместимого напольного покрытия.'),
    ],
}


def seed_services(apps, schema_editor):
    alias = schema_editor.connection.alias
    Category = apps.get_model('catalog', 'Category')
    Service = apps.get_model('catalog', 'Service')

    roots = {}
    for order, (slug, (name, icon, description)) in enumerate(ROOTS.items(), start=1):
        category, _ = Category.objects.using(alias).get_or_create(
            slug=slug,
            defaults={
                'name': name,
                'icon': icon,
                'description': description,
                'order': order,
            },
        )
        roots[slug] = category

    children = {}
    order = 1
    for root_slug, definitions in SUBCATEGORIES.items():
        for slug, name in definitions:
            category, _ = Category.objects.using(alias).get_or_create(
                slug=slug,
                defaults={
                    'name': name,
                    'parent_id': roots[root_slug].pk,
                    'description': f'Услуги категории «{name}» в Кызылорде.',
                    'order': order,
                },
            )
            children[slug] = category
            order += 1

    for child_slug, definitions in SERVICES.items():
        category = children[child_slug]
        for name, slug, description in definitions:
            # A later additive catalogue migration may move a seeded service
            # to a better matching category without changing its stable slug.
            # Treat that row as the same seed record to keep retries duplicate-free.
            existing = Service.objects.using(alias).filter(slug=slug).first()
            if existing is not None:
                continue
            Service.objects.using(alias).get_or_create(
                category_id=category.pk,
                slug=slug,
                defaults={
                    'name': name,
                    'description': description,
                    'base_price': 0,
                    'pricing_type': 'on_request',
                    'price_unit': 'за работу',
                    'is_active': True,
                },
            )


class Migration(migrations.Migration):
    dependencies = [('catalog', '0004_service_pricing_type')]
    operations = [migrations.RunPython(seed_services, migrations.RunPython.noop)]
