import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:qolqanat/core/widgets/service_artwork.dart';
import 'package:qolqanat/features/providers/data/providers_repository.dart';
import 'package:qolqanat/features/auth/data/auth_models.dart';
import 'package:qolqanat/features/catalog/data/catalog_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('local service artwork', () {
    test('matches known catalog categories to relevant supplied artwork', () {
      expect(
        categoryArtwork(
          name: 'Уборка',
          slug: 'cleaning',
          icon: 'cleaning_services',
        ),
        'assets/images/services/categories/cleaning.jpg',
      );
      expect(
        categoryArtwork(
          name: 'Сборка мебели',
          slug: 'furniture',
          icon: 'chair',
        ),
        'assets/images/services/categories/furniture_assembly.jpg',
      );
    });

    test('matches service illustrations and leaves unknown services open', () {
      expect(
        serviceArtwork(name: 'Ремонт стиральной машины', slug: 'washer-repair'),
        'assets/images/icon/Washing Machine Repair.png',
      );
      expect(serviceArtwork(name: 'New service', slug: 'unknown'), isNull);
    });

    test('referenced artwork is bundled as Flutter assets', () async {
      for (final path in [
        'assets/images/services/categories/plumbing.jpg',
        'assets/images/services/categories/electrical.jpg',
        'assets/images/services/categories/cleaning.jpg',
        'assets/images/services/categories/appliance_repair.jpg',
        'assets/images/services/categories/furniture_assembly.jpg',
        'assets/images/services/categories/painting.jpg',
        'assets/images/services/categories/renovation.jpg',
        'assets/images/services/categories/air_conditioning.jpg',
        'assets/images/services/categories/handyman.jpg',
        'assets/images/services/banners/home_renovation.jpg',
        'assets/images/icon/Cleaning.png',
        'assets/images/icon/Furniture Assembly.png',
        'assets/images/icon/Washing Machine Repair.png',
        'assets/images/services/categories/AC repair.jpeg',
        'assets/images/services/categories/Air Purifier Service.jpeg',
        'assets/images/services/categories/Cupboard repair & installation.jpeg',
        'assets/images/services/categories/Deep chimney service.jpeg',
        'assets/images/services/categories/Full Home By Room Cleaning.png',
        'assets/images/services/categories/Full Home Painting.png',
        'assets/images/services/categories/Geyser service.jpeg',
        'assets/images/services/categories/Kitchen Cleaning.png',
        'assets/images/services/categories/Laptop Repair.png',
        'assets/images/services/categories/Living & Bedroom Cleaning.png',
        'assets/images/services/categories/Plumber consultation.jpeg',
        'assets/images/services/categories/Stove Service & Repair.png',
        'assets/images/services/categories/Switch replace.jpeg',
        'assets/images/services/categories/Tap repair.jpeg',
        'assets/images/services/categories/TV check-up.jpeg',
        'assets/images/services/categories/Wall Panels.jpeg',
        'assets/images/services/categories/Washing machine check-up.jpeg',
        'assets/images/services/categories/Water Purifier Service & Installation.jpeg',
        'assets/images/services/categories/Electrician consultation.jpeg',
        'assets/images/icon/Ac Cleaning & Repair.jpg',
        'assets/images/icon/Cockroach, Ant & Bed Bugs.png',
        'assets/images/icon/Electrician.png',
        'assets/images/icon/Furniture Deep Cleaning.png',
        'assets/images/icon/Geyser Service & Repair.png',
        'assets/images/icon/Kitchen Cleaning.png',
        'assets/images/icon/Laptop Repair.png',
        'assets/images/icon/Microwave Repair.png',
        'assets/images/icon/Native Smart Lock.png',
        'assets/images/icon/Plumber.png',
        'assets/images/icon/Television Repair.png',
        'assets/images/icon/Water Purifier Service & Installation.png',
        'assets/images/icon/Air Cooler Service & Repair.png',
        'assets/images/icon/Bundles.jpg',
        'assets/images/icon/Cleaning & Pest Control.png',
        'assets/images/icon/Daily Cleaning.png',
        'assets/images/icon/Electrician, Plumber & Carpenter.png',
        'assets/images/icon/Festival Lights Installation.png',
        'assets/images/icon/Full Home Deep Cleaning.jpg',
        'assets/images/icon/Hair Salon For Women.jpg',
        'assets/images/icon/Handyman.png',
        'assets/images/icon/Inverter.jpg',
        'assets/images/icon/Lashes & Nail Extensions.jpg',
        'assets/images/icon/Makeup, Saree & Styling.png',
        'assets/images/icon/Massage.png',
        "assets/images/icon/Men's Salon & Massage.png",
        'assets/images/icon/Painters.png',
        'assets/images/icon/Refrigerator Repair.png',
        'assets/images/icon/Salon For Men.jpg',
        'assets/images/icon/Stove Service & Repair.png',
        'assets/images/icon/Talk To Expert.png',
        'assets/images/icon/Wall Panels.png',
        'assets/images/icon/Weekly biweekly.png',
        "assets/images/icon/Women's Salon & Spa.png",
        'assets/images/icon/door set.png',
        'assets/images/icon/women.jpg',
      ]) {
        final asset = await rootBundle.load(path);
        expect(asset.lengthInBytes, greaterThan(0), reason: path);
      }
    });
  });

  test('provider query keys compare parameters by value', () {
    expect(
      ProviderQuery({'search': 'plumber', 'available': 'true'}),
      ProviderQuery({'available': 'true', 'search': 'plumber'}),
    );
  });

  test('catalog models preserve category hierarchy and real service pricing', () {
    final root = CategoryModel.fromJson({
      'id': 4,
      'name': 'Сантехника',
      'slug': 'plumbing',
      'services_count': 2,
      'parent': null,
    });
    final child = CategoryModel.fromJson({
      'id': 5,
      'name': 'Устранение протечек',
      'slug': 'leak-repair',
      'services_count': 1,
      'parent': 4,
    });
    final service = ServiceModel.fromJson({
      'id': 8,
      'name': 'Ремонт крана',
      'slug': 'tap-repair',
      'base_price': '0.00',
      'pricing_type': 'on_request',
      'category': 5,
      'category_name': 'Устранение протечек',
      'category_slug': 'leak-repair',
    });

    expect(root.parentId, isNull);
    expect(child.parentId, root.id);
    expect(service.basePrice, 0);
    expect(service.pricingType, 'on_request');
    expect(service.categorySlug, child.slug);
    final localizedRoot = CategoryModel.fromJson({
      'id': 6,
      'name': 'Уборка',
      'slug': 'cleaning',
      'translations': {
        'kk': {'name': 'Үй тазалау'},
        'en': {'name': 'Cleaning'},
      },
      'image_asset': 'assets/images/services/categories/cleaning.jpg',
      'icon_asset': 'assets/images/icon/Cleaning.png',
    });
    expect(localizedRoot.localizedName('kk'), 'Үй тазалау');
    expect(localizedRoot.localizedName('en'), 'Cleaning');
    expect(localizedRoot.imageAsset, 'assets/images/services/categories/cleaning.jpg');
  });

  test('provider offer parser distinguishes fixed and quote pricing', () {
    final quote = ProviderServiceItem.fromJson({
      'id': 11,
      'service': 8,
      'service_name': 'Ремонт крана',
      'category_name': 'Сантехника',
      'category_id': 3,
      'price': '0.00',
      'pricing_type': 'on_request',
      'price_unit': 'за работу',
      'description': 'Осмотр перед оценкой стоимости.',
      'experience_years': 5,
      'is_active': true,
      'created_at': '2026-12-18T10:00:00Z',
    });

    expect(quote.pricingType, 'on_request');
    expect(quote.price, 0);
    expect(quote.experienceYears, 5);
    expect(quote.isActive, isTrue);
  });
}
