from django.db import migrations, models


ROOTS = {
    'cleaning': {
        'translations': {'ru': {'name': 'Уборка'}, 'kk': {'name': 'Үй тазалау'}, 'en': {'name': 'Cleaning'}},
        'image': 'assets/images/services/categories/cleaning.jpg', 'icon': 'assets/images/icon/Cleaning.png', 'order': 1,
    },
    'plumbing': {
        'translations': {'ru': {'name': 'Сантехника'}, 'kk': {'name': 'Сантехника'}, 'en': {'name': 'Plumbing'}},
        'image': 'assets/images/services/categories/plumbing.jpg', 'icon': 'assets/images/icon/Plumber.png', 'order': 2,
    },
    'electrical': {
        'translations': {'ru': {'name': 'Электрика'}, 'kk': {'name': 'Электр жұмыстары'}, 'en': {'name': 'Electrical'}},
        'image': 'assets/images/services/categories/electrical.jpg', 'icon': 'assets/images/icon/Electrician.png', 'order': 3,
    },
    'appliance-repair': {
        'translations': {'ru': {'name': 'Ремонт техники'}, 'kk': {'name': 'Тұрмыстық техника жөндеу'}, 'en': {'name': 'Appliance repair'}},
        'image': 'assets/images/services/categories/appliance_repair.jpg', 'icon': 'assets/images/icon/Refrigerator Repair.png', 'order': 4,
    },
    'air-conditioning': {
        'translations': {'ru': {'name': 'Климатическая техника'}, 'kk': {'name': 'Климаттық техника'}, 'en': {'name': 'Climate services'}},
        'image': 'assets/images/services/categories/air_conditioning.jpg', 'icon': 'assets/images/icon/Ac Cleaning & Repair.jpg', 'order': 5,
    },
    'handyman': {
        'translations': {'ru': {'name': 'Мелкий ремонт и монтаж'}, 'kk': {'name': 'Ұсақ жөндеу және монтаж'}, 'en': {'name': 'Home repairs & installation'}},
        'image': 'assets/images/services/categories/handyman.jpg', 'icon': 'assets/images/icon/Handyman.png', 'order': 6,
    },
    'renovation': {
        'translations': {'ru': {'name': 'Отделочные работы'}, 'kk': {'name': 'Әрлеу жұмыстары'}, 'en': {'name': 'Finishing work'}},
        'image': 'assets/images/services/categories/renovation.jpg', 'icon': 'assets/images/icon/Painters.png', 'order': 7,
    },
}

# Categories are grouped around household jobs that customers recognize. The
# legacy Furniture Assembly and Painting category records stay in place and
# become children; no category or service rows are deleted.
REPARENT = {'furniture-assembly': 'handyman', 'painting': 'renovation'}
SERVICE_MOVES = {
    'furniture-assembly-home': ('furniture-assembly', ('assemble-furniture', 'secure-furniture')),
    'wall-finishing': ('painting', ('paint-room',)),
}
CHILDREN = [
    ('cleaning', 'deep-cleaning', {'ru':'Генеральная уборка','kk':'Күрделі тазалау','en':'Deep cleaning'}, 'Full Home By Room Cleaning.png', 'Daily Cleaning.png'),
    ('cleaning', 'kitchen-cleaning', {'ru':'Уборка кухни','kk':'Асүйді тазалау','en':'Kitchen cleaning'}, 'Kitchen Cleaning.png', 'Kitchen Cleaning.png'),
    ('cleaning', 'upholstery-cleaning', {'ru':'Химчистка мебели','kk':'Жұмсақ жиһазды тазалау','en':'Upholstery cleaning'}, 'Living & Bedroom Cleaning.png', 'Furniture Deep Cleaning.png'),
    ('cleaning', 'pest-control', {'ru':'Обработка от насекомых','kk':'Зиянкестерге қарсы өңдеу','en':'Pest control'}, '', 'Cockroach, Ant & Bed Bugs.png'),
    ('air-conditioning', 'air-conditioner-service', {'ru':'Кондиционеры','kk':'Кондиционерлер','en':'Air conditioners'}, 'AC repair.jpeg', 'Ac Cleaning & Repair.jpg'),
    ('air-conditioning', 'air-purifier-service', {'ru':'Очистители воздуха','kk':'Ауа тазартқыштар','en':'Air purifiers'}, 'Air Purifier Service.jpeg', ''),
    ('appliance-repair', 'small-appliance-repair', {'ru':'Техника и электроника','kk':'Техника мен электроника','en':'Appliances & electronics'}, 'appliance_repair.jpg', ''),
    ('plumbing', 'water-heaters', {'ru':'Водонагреватели','kk':'Су жылытқыштар','en':'Water heaters'}, 'Geyser service.jpeg', 'Geyser Service & Repair.png'),
    ('plumbing', 'water-purifiers', {'ru':'Фильтры для воды','kk':'Су сүзгілері','en':'Water purifiers'}, 'Water Purifier Service & Installation.jpeg', 'Water Purifier Service & Installation.png'),
    ('handyman', 'door-locks', {'ru':'Двери и замки','kk':'Есік пен құлыптар','en':'Doors & locks'}, 'Cupboard repair & installation.jpeg', 'Native Smart Lock.png'),
    ('handyman', 'furniture-assembly-home', {'ru':'Сборка мебели','kk':'Жиһаз құрастыру','en':'Furniture assembly'}, 'furniture_assembly.jpg', 'Furniture Assembly.png'),
    ('renovation', 'painting-walls', {'ru':'Покраска стен','kk':'Қабырғаларды бояу','en':'Wall painting'}, 'Full Home Painting.png', 'Painters.png'),
    ('renovation', 'wall-panels', {'ru':'Стеновые панели','kk':'Қабырға панельдері','en':'Wall panels'}, 'Wall Panels.jpeg', 'Wall Panels.png'),
]

LEGACY_CHILDREN = {
    'socket-switch': ({'ru':'Розетки и выключатели','kk':'Розеткалар мен қосқыштар','en':'Sockets & switches'}, 'Switch replace.jpeg', 'Electrician.png'),
    'lighting-installation': ({'ru':'Освещение','kk':'Жарықтандыру','en':'Lighting'}, 'Electrician consultation.jpeg', 'Festival Lights Installation.png'),
    'wiring-repair': ({'ru':'Электропроводка','kk':'Электр сымдары','en':'Wiring'}, 'electrical.jpg', 'Electrician.png'),
    'leak-repair': ({'ru':'Протечки','kk':'Су ағуы','en':'Leaks'}, 'Tap repair.jpeg', 'Plumber.png'),
    'faucet-installation': ({'ru':'Смесители и сантехника','kk':'Араластырғыштар мен сантехника','en':'Faucets & plumbing'}, 'Tap repair.jpeg', 'Plumber.png'),
    'drain-cleaning': ({'ru':'Сливы и засоры','kk':'Су ағарлар мен бітелулер','en':'Drains & clogs'}, 'Plumber consultation.jpeg', 'Plumber.png'),
    'washing-machine-repair': ({'ru':'Стиральные машины','kk':'Кір жуғыш машиналар','en':'Washing machines'}, 'Washing machine check-up.jpeg', 'Washing Machine Repair.png'),
    'refrigerator-repair': ({'ru':'Холодильники','kk':'Тоңазытқыштар','en':'Refrigerators'}, 'appliance_repair.jpg', 'Refrigerator Repair.png'),
    'dishwasher-repair': ({'ru':'Посудомоечные машины','kk':'Ыдыс жуғыш машиналар','en':'Dishwashers'}, 'appliance_repair.jpg', ''),
    'furniture-assembly-home': ({'ru':'Сборка мебели','kk':'Жиһаз құрастыру','en':'Furniture assembly'}, 'furniture_assembly.jpg', 'Furniture Assembly.png'),
    'lock-and-hardware': ({'ru':'Замки и дверная фурнитура','kk':'Құлыптар мен есік фурнитурасы','en':'Locks & door hardware'}, 'Cupboard repair & installation.jpeg', 'Native Smart Lock.png'),
    'fixtures-installation': ({'ru':'Монтаж карнизов и полок','kk':'Перде жақтауы мен сөрелерді орнату','en':'Curtain rails & shelves'}, 'furniture_assembly.jpg', 'Furniture Assembly.png'),
    'wall-finishing': ({'ru':'Стены и покраска','kk':'Қабырғалар мен бояу','en':'Walls & painting'}, 'painting.jpg', 'Painters.png'),
    'tile-repair': ({'ru':'Плитка и затирка','kk':'Плитка мен тігіс толтырғышы','en':'Tiles & grout'}, 'renovation.jpg', 'Wall Panels.png'),
    'floor-finishing': ({'ru':'Напольное покрытие','kk':'Еден жабыны','en':'Flooring'}, 'renovation.jpg', 'Wall Panels.png'),
    'furniture-assembly': ({'ru':'Мебель и монтаж','kk':'Жиһаз және монтаж','en':'Furniture & installation'}, 'furniture_assembly.jpg', 'Furniture Assembly.png'),
    'painting': ({'ru':'Покраска','kk':'Бояу жұмыстары','en':'Painting'}, 'painting.jpg', 'Painters.png'),
}

SERVICE_TRANSLATIONS = {
    'replace-socket': ('Замена розетки или выключателя','Розетка немесе қосқышты ауыстыру','Replace a socket or switch'),
    'inspect-socket': ('Диагностика розетки','Розетканы тексеру','Socket inspection'),
    'install-light-fixture': ('Установка светильника','Шамды орнату','Light fixture installation'),
    'repair-lighting': ('Ремонт освещения','Жарықтандыруды жөндеу','Lighting repair'),
    'inspect-wiring': ('Диагностика электропроводки','Электр сымдарын тексеру','Wiring inspection'),
    'repair-leak': ('Устранение протечки','Судың ағуын тоқтату','Leak repair'),
    'replace-siphon': ('Замена сифона','Сифонды ауыстыру','Replace a sink trap'),
    'install-faucet': ('Установка смесителя','Араластырғышты орнату','Faucet installation'),
    'repair-toilet-cistern': ('Ремонт бачка унитаза','Дәретхана багын жөндеу','Toilet cistern repair'),
    'clear-drain': ('Прочистка слива','Су ағарды тазалау','Drain clearing'),
    'diagnose-washing-machine': ('Диагностика стиральной машины','Кір жуғыш машинаны тексеру','Washing machine diagnosis'),
    'diagnose-refrigerator': ('Диагностика холодильника','Тоңазытқышты тексеру','Refrigerator diagnosis'),
    'diagnose-dishwasher': ('Диагностика посудомоечной машины','Ыдыс жуғыш машинаны тексеру','Dishwasher diagnosis'),
    'assemble-furniture': ('Сборка корпусной мебели','Корпустық жиһазды құрастыру','Furniture assembly'),
    'secure-furniture': ('Крепление мебели к стене','Жиһазды қабырғаға бекіту','Secure furniture to a wall'),
    'replace-door-hardware': ('Замена ручки или замка','Тұтқа немесе құлыпты ауыстыру','Door handle or lock replacement'),
    'install-curtain-rail-shelf': ('Монтаж карниза или полки','Перде жақтауын немесе сөрені орнату','Curtain rail or shelf installation'),
    'repair-wall-finish': ('Локальный ремонт стены','Қабырғаны жергілікті жөндеу','Local wall repair'),
    'paint-room': ('Покраска помещения','Бөлмені бояу','Room painting'),
    'replace-damaged-tile': ('Замена повреждённой плитки','Зақымдалған тақтаны ауыстыру','Replace a damaged tile'),
    'renew-grout': ('Обновление затирки','Тігістерді жаңарту','Grout renewal'),
    'repair-flooring': ('Локальный ремонт пола','Еденді жергілікті жөндеу','Local floor repair'),
}

NEW_SERVICES = [
    ('deep-cleaning','Уборка','deep-cleaning','Генеральная уборка','Глубокая уборка жилых помещений; состав работ согласуется до заказа.','Full Home By Room Cleaning.png','Daily Cleaning.png'),
    ('kitchen-cleaning','Уборка кухни','kitchen-cleaning','Уборка кухни','Очистка кухонных поверхностей и вытяжки; объём зависит от состояния кухни.','Kitchen Cleaning.png','Kitchen Cleaning.png'),
    ('upholstery-cleaning','Химчистка мебели','upholstery-cleaning','Чистка мягкой мебели','Очистка диванов и кресел с предварительным подбором метода для материала.','Living & Bedroom Cleaning.png','Furniture Deep Cleaning.png'),
    ('pest-control','Обработка от насекомых','pest-control','Обработка от насекомых','Обработка помещения от бытовых насекомых; меры безопасности согласуются со специалистом.','','Cockroach, Ant & Bed Bugs.png'),
    ('air-conditioner-service','Климатическая техника','air-conditioner-service','Обслуживание кондиционера','Осмотр и обслуживание кондиционера; объём и необходимость запчастей уточняются после диагностики.','AC repair.jpeg','Ac Cleaning & Repair.jpg'),
    ('air-purifier-service','Климатическая техника','air-purifier-service','Обслуживание очистителя воздуха','Проверка устройства и замена совместимых фильтров при наличии детали.','Air Purifier Service.jpeg','Air Cooler Service & Repair.png'),
    ('stove-diagnosis','Кухонная техника','small-appliance-repair','Диагностика плиты','Проверка плиты и согласование ремонта после осмотра.','Stove Service & Repair.png','Stove Service & Repair.png'),
    ('microwave-diagnosis','Техника и электроника','small-appliance-repair','Диагностика микроволновой печи','Проверка микроволновой печи и согласование ремонта после диагностики.','appliance_repair.jpg','Microwave Repair.png'),
    ('door-repair','Двери и замки','door-locks','Ремонт двери или замка','Регулировка двери и замена совместимой фурнитуры после осмотра.','Cupboard repair & installation.jpeg','Native Smart Lock.png'),
    ('wall-panel-installation','Стеновые панели','wall-panels','Монтаж стеновых панелей','Монтаж панелей после замера и оценки основания стены.','Wall Panels.jpeg','Wall Panels.png'),
    ('geyser-service','Водонагреватели','water-heaters','Обслуживание водонагревателя','Проверка водонагревателя и согласование ремонта после осмотра.','Geyser service.jpeg','Geyser Service & Repair.png'),
    ('water-filter-installation','Фильтры для воды','water-purifiers','Установка фильтра для воды','Проверка совместимости и установка фильтра или системы очистки воды.','Water Purifier Service & Installation.jpeg','Water Purifier Service & Installation.png'),
    ('television-diagnosis','Техника и электроника','small-appliance-repair','Диагностика телевизора','Проверка телевизора и согласование ремонта после диагностики.','TV check-up.jpeg','Television Repair.png'),
    ('laptop-diagnosis','Техника и электроника','small-appliance-repair','Диагностика ноутбука','Проверка ноутбука и согласование ремонта после диагностики.','Laptop Repair.png','Laptop Repair.png'),
    ('chimney-cleaning','Уборка кухни','kitchen-cleaning','Чистка кухонной вытяжки','Очистка вытяжки и доступных фильтров; состояние и объём работ уточняются до заказа.','Deep chimney service.jpeg','Kitchen Cleaning.png'),
]

NEW_TRANSLATIONS = {
    'deep-cleaning': {'kk': ('Күрделі тазалау','Тұрғын үйді терең тазалау; жұмыс көлемі тапсырысқа дейін келісіліп алынады.'), 'en': ('Deep cleaning','Thorough home cleaning; the scope is agreed before booking.')},
    'kitchen-cleaning': {'kk': ('Асүйді тазалау','Асүй беттері мен сорғышты тазалау; жұмыс көлемі асүйдің күйіне байланысты.'), 'en': ('Kitchen cleaning','Cleaning kitchen surfaces and the extractor; scope depends on the kitchen condition.')},
    'upholstery-cleaning': {'kk': ('Жұмсақ жиһазды тазалау','Материалға сай әдісті таңдап, диван мен креслоларды тазалау.'), 'en': ('Upholstery cleaning','Cleaning sofas and chairs with a method suited to the fabric.')},
    'pest-control': {'kk': ('Зиянкестерге қарсы өңдеу','Үй жәндіктеріне қарсы өңдеу; қауіпсіздік шараларын маманмен келісіңіз.'), 'en': ('Pest control','Treatment for household pests; agree safety precautions with the specialist.')},
    'air-conditioner-service': {'kk': ('Кондиционерге қызмет көрсету','Кондиционерді тексеру және қызмет көрсету; бөлшектер қажеттілігі диагностикадан кейін анықталады.'), 'en': ('Air conditioner service','Inspection and service; parts requirements are confirmed after diagnosis.')},
    'air-purifier-service': {'kk': ('Ауа тазартқышқа қызмет көрсету','Құрылғыны тексеру және қолжетімді болса үйлесімді сүзгіні ауыстыру.'), 'en': ('Air purifier service','Device inspection and compatible filter replacement when available.')},
    'stove-diagnosis': {'kk': ('Плитаны тексеру','Плитаны тексеріп, қараудан кейін жөндеу құнын келісу.'), 'en': ('Stove diagnosis','Inspect the stove and agree repair scope after assessment.')},
    'microwave-diagnosis': {'kk': ('Микротолқынды пешті тексеру','Микротолқынды пешті тексеріп, диагностикадан кейін жөндеуді келісу.'), 'en': ('Microwave diagnosis','Inspect the microwave and agree repairs after diagnosis.')},
    'door-repair': {'kk': ('Есік не құлыпты жөндеу','Есікті реттеу және тексергеннен кейін үйлесімді фурнитураны ауыстыру.'), 'en': ('Door or lock repair','Adjust the door or replace compatible hardware after inspection.')},
    'wall-panel-installation': {'kk': ('Қабырға панельдерін орнату','Өлшеп, қабырға негізін бағалағаннан кейін панельдерді орнату.'), 'en': ('Wall panel installation','Install panels after measuring and checking the wall surface.')},
    'geyser-service': {'kk': ('Су жылытқышқа қызмет көрсету','Су жылытқышты тексеріп, қараудан кейін жөндеуді келісу.'), 'en': ('Water heater service','Inspect the water heater and agree repairs after assessment.')},
    'water-filter-installation': {'kk': ('Су сүзгісін орнату','Сүзгі жүйесінің сәйкестігін тексеріп, орнату.'), 'en': ('Water filter installation','Check compatibility and install a water filter system.')},
    'television-diagnosis': {'kk': ('Теледидарды тексеру','Теледидарды тексеріп, диагностикадан кейін жөндеуді келісу.'), 'en': ('Television diagnosis','Inspect the television and agree repairs after diagnosis.')},
    'laptop-diagnosis': {'kk': ('Ноутбукты тексеру','Ноутбукты тексеріп, диагностикадан кейін жөндеуді келісу.'), 'en': ('Laptop diagnosis','Inspect the laptop and agree repairs after diagnosis.')},
    'chimney-cleaning': {'kk': ('Асүй сорғышын тазалау','Сорғыш пен қолжетімді сүзгілерді тазалау; жұмыс көлемі тапсырыс алдында анықталады.'), 'en': ('Kitchen extractor cleaning','Clean the extractor and accessible filters; agree the scope before booking.')},
}


def apply_catalog_metadata(apps, schema_editor):
    db = schema_editor.connection.alias
    Category = apps.get_model('catalog', 'Category')
    Service = apps.get_model('catalog', 'Service')
    categories = {obj.slug: obj for obj in Category.objects.using(db).all()}

    # Preserve service IDs and all provider/order links while aligning older
    # seeded rows with the customer-facing grouping.
    for old_slug, (new_slug, service_slugs) in SERVICE_MOVES.items():
        old_category = categories.get(old_slug)
        new_category = categories.get(new_slug)
        if old_category and new_category:
            Service.objects.using(db).filter(
                category_id=old_category.pk, slug__in=service_slugs,
            ).update(category_id=new_category.pk)

    for slug, parent_slug in REPARENT.items():
        child = categories.get(slug)
        parent = categories.get(parent_slug)
        if child and parent and child.parent_id != parent.pk:
            Category.objects.using(db).filter(pk=child.pk).update(parent_id=parent.pk)
            child.parent_id = parent.pk

    for slug, meta in ROOTS.items():
        category = categories.get(slug)
        if category is None:
            continue
        Category.objects.using(db).filter(pk=category.pk).update(
            translations=meta['translations'], image_asset=meta['image'], icon_asset=meta['icon'], order=meta['order'],
        )

    for slug, (names, photo, icon) in LEGACY_CHILDREN.items():
        category = categories.get(slug)
        if category is None:
            continue
        Category.objects.using(db).filter(pk=category.pk).update(
            translations={lang: {'name': value} for lang, value in names.items()},
            image_asset='assets/images/services/categories/' + photo,
            icon_asset='assets/images/icon/' + icon,
        )

    child_map = {}
    for order, (parent_slug, slug, translations, photo, icon) in enumerate(CHILDREN, start=1):
        parent = categories.get(parent_slug)
        if parent is None:
            continue
        child, _ = Category.objects.using(db).get_or_create(
            slug=slug,
            defaults={'name': translations['ru'], 'parent_id': parent.pk, 'order': order},
        )
        child_map[slug] = child
        Category.objects.using(db).filter(pk=child.pk).update(
            parent_id=parent.pk, translations={lang: {'name': value} for lang, value in translations.items()},
            image_asset=('assets/images/services/categories/' + photo) if photo else '',
            icon_asset=('assets/images/icon/' + icon) if icon else '', order=order,
        )

    for child_slug, names in SERVICE_TRANSLATIONS.items():
        for service in Service.objects.using(db).filter(slug=child_slug):
            Service.objects.using(db).filter(pk=service.pk).update(
                translations={lang: {'name': name} for lang, name in zip(('ru','kk','en'), names)},
            )

    for child_slug, child_name, category_slug, name, description, photo, icon in NEW_SERVICES:
        category = child_map.get(category_slug) or categories.get(category_slug)
        if category is None:
            continue
        service, _ = Service.objects.using(db).get_or_create(
            category_id=category.pk, slug=child_slug,
            defaults={'name': name, 'description': description, 'base_price': 0, 'pricing_type': 'on_request', 'price_unit': 'за работу'},
        )
        localized = NEW_TRANSLATIONS.get(child_slug, {})
        translations = {'ru': {'name': name, 'description': description}}
        for language, (localized_name, localized_description) in localized.items():
            translations[language] = {'name': localized_name, 'description': localized_description}
        # Keep catalog records that already exist; only fill their new metadata.
        Service.objects.using(db).filter(pk=service.pk).update(
            translations=translations,
            image_asset=('assets/images/services/categories/' + photo) if photo else '',
            icon_asset=('assets/images/icon/' + icon) if icon else '',
        )

    # Match the existing seeded services to suitable assets by stable slug.
    image_by_slug = {
        'replace-socket': ('Switch replace.jpeg','Electrician.png'),
        'inspect-socket': ('Switch replace.jpeg','Electrician.png'),
        'install-light-fixture': ('Electrician consultation.jpeg','Festival Lights Installation.png'),
        'repair-lighting': ('Electrician consultation.jpeg','Electrician.png'),
        'inspect-wiring': ('Electrician consultation.jpeg','Electrician.png'),
        'repair-leak': ('Tap repair.jpeg','Plumber.png'),
        'replace-siphon': ('Plumber consultation.jpeg','Plumber.png'),
        'install-faucet': ('Tap repair.jpeg','Plumber.png'),
        'repair-toilet-cistern': ('Geyser service.jpeg','Plumber.png'),
        'clear-drain': ('Plumber consultation.jpeg','Plumber.png'),
        'diagnose-washing-machine': ('Washing machine check-up.jpeg','Washing Machine Repair.png'),
        'diagnose-refrigerator': ('appliance_repair.jpg','Refrigerator Repair.png'),
        'diagnose-dishwasher': ('appliance_repair.jpg','Microwave Repair.png'),
        'assemble-furniture': ('Cupboard repair & installation.jpeg','Furniture Assembly.png'),
        'secure-furniture': ('Cupboard repair & installation.jpeg','Furniture Assembly.png'),
        'replace-door-hardware': ('Cupboard repair & installation.jpeg','Native Smart Lock.png'),
        'install-curtain-rail-shelf': ('Wall Panels.jpeg','Furniture Assembly.png'),
        'repair-wall-finish': ('Wall Panels.jpeg','Painters.png'),
        'paint-room': ('Full Home Painting.png','Painters.png'),
        'replace-damaged-tile': ('renovation.jpg','Wall Panels.png'),
        'renew-grout': ('renovation.jpg','Wall Panels.png'),
        'repair-flooring': ('renovation.jpg','Wall Panels.png'),
    }
    for slug, (photo, icon) in image_by_slug.items():
        for service in Service.objects.using(db).filter(slug=slug):
            Service.objects.using(db).filter(pk=service.pk).update(
                image_asset='assets/images/services/categories/' + photo,
                icon_asset='assets/images/icon/' + icon,
            )


def reverse_metadata(apps, schema_editor):
    # Catalogue rows are retained on reverse to avoid removing provider/user data.
    pass


class Migration(migrations.Migration):
    dependencies = [('catalog', '0006_providerservice_created_at_and_more')]
    operations = [
        migrations.AddField('category', 'translations', models.JSONField(blank=True, default=dict)),
        migrations.AddField('category', 'image_asset', models.CharField(blank=True, default='', max_length=255)),
        migrations.AddField('category', 'icon_asset', models.CharField(blank=True, default='', max_length=255)),
        migrations.AddField('service', 'translations', models.JSONField(blank=True, default=dict)),
        migrations.AddField('service', 'image_asset', models.CharField(blank=True, default='', max_length=255)),
        migrations.AddField('service', 'icon_asset', models.CharField(blank=True, default='', max_length=255)),
        migrations.RunPython(apply_catalog_metadata, reverse_metadata),
    ]
