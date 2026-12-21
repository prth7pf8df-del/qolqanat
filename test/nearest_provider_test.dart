import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qolqanat/core/network/api_client.dart';
import 'package:qolqanat/core/storage/token_storage.dart';
import 'package:qolqanat/features/auth/data/auth_models.dart';
import 'package:qolqanat/features/map/presentation/map_screen.dart';
import 'package:qolqanat/features/providers/data/providers_repository.dart';

ProviderProfile _pro(int id, double? km) => ProviderProfile(
  id: id,
  displayName: 'Pro $id',
  description: '',
  experienceYears: 0,
  city: '',
  address: '',
  isAvailable: true,
  isVerified: false,
  ratingAvg: 5,
  reviewsCount: 0,
  completedOrdersCount: 0,
  latitude: 44.8,
  longitude: 65.5,
  distanceKm: km,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('nearest is the smallest distance, whatever the list order', () {
    // Sorted by rating, not distance.
    final list = [_pro(1, 4.2), _pro(2, null), _pro(3, 0.8), _pro(4, 2.5)];
    expect(nearestProvider(list)?.id, 3);
  });

  test('no nearest without known distances', () {
    expect(nearestProvider([_pro(1, null)]), isNull);
    expect(nearestProvider(const []), isNull);
  });

  test('zoom shows a wider area for a farther specialist', () {
    expect(zoomToFit(0.5), greaterThan(zoomToFit(5)));
    expect(zoomToFit(0.01), 16);
    expect(zoomToFit(500), 10);
  });

  test('sends the point and radius so the API returns distances', () async {
    final adapter = _CaptureAdapter();
    final api = ApiClient(
      _NoTokens(),
      client: Dio(BaseOptions(baseUrl: 'https://test.invalid/api'))
        ..httpClientAdapter = adapter,
    );
    await ProvidersRepository(api).getProviders(
      filters: {'lat': '44.85', 'lng': '65.5', 'radius_km': '10.0'},
    );
    expect(adapter.query, containsPair('lat', '44.85'));
    expect(adapter.query, containsPair('lng', '65.5'));
    expect(adapter.query, containsPair('radius_km', '10.0'));
  });
}

class _NoTokens extends TokenStorage {
  @override
  Future<String?> getAccess() async => null;

  @override
  Future<String?> getRefresh() async => null;
}

class _CaptureAdapter implements HttpClientAdapter {
  Map<String, dynamic> query = const {};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    query = options.queryParameters;
    return ResponseBody.fromString(
      '[]',
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
