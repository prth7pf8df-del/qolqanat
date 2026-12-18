from django.db import migrations


CATEGORIES = [
    ('plumbing', 'Сантехника', 'plumbing', 'Ремонт и установка сантехники'),
    ('electrical', 'Электрика', 'electrical_services', 'Электромонтаж и ремонт'),
    ('cleaning', 'Уборка', 'cleaning_services', 'Уборка и уход за домом'),
    ('appliance-repair', 'Ремонт техники', 'build', 'Ремонт бытовой техники'),
    ('furniture-assembly', 'Сборка мебели', 'chair', 'Сборка и установка мебели'),
    ('painting', 'Покраска', 'format_paint', 'Малярные работы'),
    ('renovation', 'Ремонт и отделка', 'home_repair_service', 'Ремонт и отделка помещений'),
    ('air-conditioning', 'Кондиционеры', 'ac_unit', 'Установка и обслуживание кондиционеров'),
    ('handyman', 'Мастер на час', 'handyman', 'Мелкий бытовой ремонт'),
]


def seed_categories(apps, schema_editor):
    Category = apps.get_model('catalog', 'Category')
    for order, (slug, name, icon, description) in enumerate(CATEGORIES, start=1):
        Category.objects.using(schema_editor.connection.alias).get_or_create(
            slug=slug,
            defaults={'name': name, 'icon': icon, 'description': description, 'order': order},
        )


class Migration(migrations.Migration):
    dependencies = [('catalog', '0001_initial')]
    operations = [migrations.RunPython(seed_categories, migrations.RunPython.noop)]
