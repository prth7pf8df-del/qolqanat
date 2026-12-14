import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/auth_controller.dart';

class CategoryModel {
  final int id; final String name; final String slug; final String icon; final String description; final int servicesCount;
  CategoryModel({required this.id, required this.name, required this.slug, required this.icon, required this.description, required this.servicesCount});
  factory CategoryModel.fromJson(Map<String, dynamic> j) => CategoryModel(
    id: j['id'], name: j['name'] ?? '', slug: j['slug'] ?? '', icon: j['icon'] ?? 'home_repair_service', description: j['description'] ?? '', servicesCount: j['services_count'] ?? 0,
  );
}

class ServiceModel {
  final int id; final String name; final String slug; final String description; final double basePrice; final String priceUnit; final int categoryId; final String categoryName; final String categorySlug;
  ServiceModel({required this.id, required this.name, required this.slug, required this.description, required this.basePrice, required this.priceUnit, required this.categoryId, required this.categoryName, required this.categorySlug});
  factory ServiceModel.fromJson(Map<String, dynamic> j) => ServiceModel(
    id: j['id'], name: j['name'] ?? '', slug: j['slug'] ?? '', description: j['description'] ?? '',
    basePrice: double.tryParse(j['base_price']?.toString() ?? '0') ?? 0,
    priceUnit: j['price_unit'] ?? 'за услугу', categoryId: j['category'] ?? 0, categoryName: j['category_name'] ?? '', categorySlug: j['category_slug'] ?? '',
  );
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
      if (categorySlug != null) 'category__slug': categorySlug,
      if (search != null && search.isNotEmpty) 'search': search,
    });
    final list = _unwrapList(res.data);
    return list.map((e) => ServiceModel.fromJson(e)).toList();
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
