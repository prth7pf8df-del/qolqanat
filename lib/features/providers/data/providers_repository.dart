import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/auth_controller.dart';
import '../../auth/data/auth_models.dart';

class ProvidersRepository {
  ProvidersRepository(this._api);
  final ApiClient _api;

  Future<List<ProviderProfile>> getProviders({String? category, String? search, bool? available, String? ordering}) async {
    final res = await _api.dio.get('/providers/', queryParameters: {
      if (category != null && category.isNotEmpty) 'category': category,
      if (search != null && search.isNotEmpty) 'search': search,
      if (available == true) 'available': 'true',
      if (ordering != null) 'ordering': ordering,
    });
    final list = _unwrapList(res.data);
    return list.map((e) => ProviderProfile.fromJson(e)).toList();
  }

  Future<ProviderProfile> getProvider(int id) async {
    final res = await _api.dio.get('/auth/providers/$id/');
    return ProviderProfile.fromJson(res.data);
  }
}

List<dynamic> _unwrapList(dynamic data) {
  if (data is List) return data;
  if (data is Map && data['results'] is List) return data['results'] as List;
  return [];
}

final providersRepositoryProvider = Provider<ProvidersRepository>((ref) => ProvidersRepository(ref.watch(apiClientProvider)));
final providersListProvider = FutureProvider.autoDispose.family<List<ProviderProfile>, Map<String, String?>>((ref, params) {
  return ref.watch(providersRepositoryProvider).getProviders(
    category: params['category'],
    search: params['search'],
    available: params['available'] == 'true',
    ordering: params['ordering'],
  );
});
final providerDetailProvider = FutureProvider.autoDispose.family<ProviderProfile, int>((ref, id) => ref.watch(providersRepositoryProvider).getProvider(id));
