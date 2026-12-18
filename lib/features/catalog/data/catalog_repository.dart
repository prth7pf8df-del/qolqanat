import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/auth_controller.dart';

class CategoryModel {
  final int id; final String name; final String slug; final String icon; final String description; final int servicesCount; final int? parentId;
  final Map<String, dynamic> translations; final String imageAsset; final String iconAsset;
  CategoryModel({required this.id, required this.name, required this.slug, required this.icon, required this.description, required this.servicesCount, this.parentId, this.translations = const {}, this.imageAsset = '', this.iconAsset = ''});
  factory CategoryModel.fromJson(Map<String, dynamic> j) => CategoryModel(
    id: j['id'], name: j['name'] ?? '', slug: j['slug'] ?? '', icon: j['icon'] ?? 'home_repair_service', description: j['description'] ?? '', servicesCount: j['services_count'] ?? 0, parentId: j['parent'] as int?,
    translations: Map<String, dynamic>.from(j['translations'] ?? const {}), imageAsset: j['image_asset'] ?? '', iconAsset: j['icon_asset'] ?? '',
  );

  String localizedName(String locale) => _localized(translations, locale, 'name', name);
  String localizedDescription(String locale) => _localized(translations, locale, 'description', description);
}

class ServiceModel {
  final int id; final String name; final String slug; final String description; final double basePrice; final String pricingType; final String priceUnit; final int categoryId; final String categoryName; final String categorySlug;
  final Map<String, dynamic> translations; final String imageAsset; final String iconAsset;
  ServiceModel({required this.id, required this.name, required this.slug, required this.description, required this.basePrice, required this.pricingType, required this.priceUnit, required this.categoryId, required this.categoryName, required this.categorySlug, this.translations = const {}, this.imageAsset = '', this.iconAsset = ''});
  factory ServiceModel.fromJson(Map<String, dynamic> j) => ServiceModel(
    id: j['id'], name: j['name'] ?? '', slug: j['slug'] ?? '', description: j['description'] ?? '',
    basePrice: double.tryParse(j['base_price']?.toString() ?? '0') ?? 0,
    pricingType: j['pricing_type'] ?? 'on_request',
    priceUnit: j['price_unit'] ?? 'за услугу', categoryId: j['category'] ?? 0, categoryName: j['category_name'] ?? '', categorySlug: j['category_slug'] ?? '',
    translations: Map<String, dynamic>.from(j['translations'] ?? const {}), imageAsset: j['image_asset'] ?? '', iconAsset: j['icon_asset'] ?? '',
  );

  String localizedName(String locale) => _localized(translations, locale, 'name', name);
  String localizedDescription(String locale) => _localized(translations, locale, 'description', description);
}

String _localized(Map<String, dynamic> translations, String locale, String key, String fallback) {
  final localized = translations[locale];
  if (localized is Map && localized[key] is String && (localized[key] as String).isNotEmpty) return localized[key] as String;
  final russian = translations['ru'];
  if (russian is Map && russian[key] is String && (russian[key] as String).isNotEmpty) return russian[key] as String;
  return fallback;
}

class CatalogRepository {
  CatalogRepository(this._api);
  final ApiClient _api;

  Future<List<CategoryModel>> getCategories() async {
    final res = await _api.dio.get('/categories/');
    final list = _unwrapList(res.data);
    return list.map((e) => CategoryModel.fromJson(e)).toList();
  }

  Future<List<ServiceModel>> getServices({String? categorySlug, String? search}) async {
    final res = await _api.dio.get('/services/', queryParameters: {
      ...?(categorySlug == null ? null : {'category__slug': categorySlug}),
      ...?(search == null || search.isEmpty ? null : {'search': search}),
    });
    final list = _unwrapList(res.data);
    return list.map((e) => ServiceModel.fromJson(e)).toList();
  }

  Future<ServiceModel> getService(int id) async {
    final res = await _api.dio.get('/services/$id/');
    return ServiceModel.fromJson((res.data as Map).cast<String, dynamic>());
  }
}

List<dynamic> _unwrapList(dynamic data) {
  if (data is List) return data;
  if (data is Map && data['results'] is List) return data['results'] as List;
  return [];
}

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) => CatalogRepository(ref.watch(apiClientProvider)));
final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) => ref.watch(catalogRepositoryProvider).getCategories());
final servicesProvider = FutureProvider.family<List<ServiceModel>, String?>((ref, categorySlug) => ref.watch(catalogRepositoryProvider).getServices(categorySlug: categorySlug));
final serviceDetailProvider = FutureProvider.autoDispose.family<ServiceModel, int>(
  (ref, id) => ref.watch(catalogRepositoryProvider).getService(id),
);
