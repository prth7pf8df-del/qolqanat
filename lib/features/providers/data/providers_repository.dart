import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/auth_controller.dart';
import '../../auth/data/auth_models.dart';

class ProvidersRepository {
  ProvidersRepository(this._api);
  final ApiClient _api;

  Future<List<ProviderProfile>> getProviders({
    String? category,
    String? service,
    String? search,
    bool? available,
    String? ordering,
    Map<String, String?>? filters,
  }) async {
    final res = await _api.dio.get(
      '/providers/',
      queryParameters: {
        if (category != null && category.isNotEmpty) 'category': category,
        if (service != null && service.isNotEmpty) 'service': service,
        if (search != null && search.isNotEmpty) 'search': search,
        if (available == true) 'available': 'true',
        if (filters?['min_price']?.isNotEmpty == true)
          'min_price': filters!['min_price'],
        if (filters?['max_price']?.isNotEmpty == true)
          'max_price': filters!['max_price'],
        if (filters?['min_rating']?.isNotEmpty == true)
          'min_rating': filters!['min_rating'],
        if (filters?['min_experience']?.isNotEmpty == true)
          'min_experience': filters!['min_experience'],
        if (filters?['city']?.isNotEmpty == true) 'city': filters!['city'],
        // A precise point: the API then returns distance_km and sorts by it.
        for (final key in const ['lat', 'lng', 'radius_km'])
          if (filters?[key]?.isNotEmpty == true) key: filters![key],
        if (filters?['verified'] == 'true') 'verified': 'true',
        'ordering': ?ordering,
      },
    );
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

final providersRepositoryProvider = Provider<ProvidersRepository>(
  (ref) => ProvidersRepository(ref.watch(apiClientProvider)),
);

/// Riverpod family keys need value equality. A raw Map uses identity equality,
/// which caused every parent rebuild to issue another identical API request.
class ProviderQuery {
  ProviderQuery(Map<String, String?> values)
    : values = Map.unmodifiable(Map<String, String?>.from(values));

  final Map<String, String?> values;

  @override
  bool operator ==(Object other) {
    if (other is! ProviderQuery || other.values.length != values.length) {
      return false;
    }
    return values.entries.every(
      (entry) => other.values[entry.key] == entry.value,
    );
  }

  @override
  int get hashCode {
    final keys = values.keys.toList()..sort();
    return Object.hashAll(keys.map((key) => Object.hash(key, values[key])));
  }
}

final providersListProvider = FutureProvider.autoDispose
    .family<List<ProviderProfile>, ProviderQuery>((ref, query) {
      final params = query.values;
      return ref
          .watch(providersRepositoryProvider)
          .getProviders(
            category: params['category'],
            service: params['service'],
            search: params['search'],
            available: params['available'] == 'true',
            ordering: params['ordering'],
            filters: params,
          );
    });
final providerDetailProvider = FutureProvider.autoDispose
    .family<ProviderProfile, int>(
      (ref, id) => ref.watch(providersRepositoryProvider).getProvider(id),
    );
