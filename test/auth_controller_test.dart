import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qolqanat/core/network/api_client.dart';
import 'package:qolqanat/core/storage/token_storage.dart';
import 'package:qolqanat/features/auth/data/auth_controller.dart';

void main() {
  test(
    'registration saves tokens and loads the authenticated profile',
    () async {
      final storage = _MemoryTokenStorage();
      final adapter = _AuthAdapter();
      final client = ApiClient(
        storage,
        client: Dio(BaseOptions(baseUrl: 'https://test.invalid/api'))
          ..httpClientAdapter = adapter,
      );
      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          apiClientProvider.overrideWithValue(client),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(authControllerProvider.notifier)
          .register(
            email: 'person@example.com',
            username: 'person',
            firstName: 'Test',
            lastName: 'Person',
            phone: '+77001234567',
            password: 'StrongPass123!',
            passwordConfirm: 'StrongPass123!',
            role: 'customer',
          );

      final state = container.read(authControllerProvider);
      expect(state.isAuthenticated, isTrue);
      expect(state.user?.email, 'person@example.com');
      expect(state.user?.customerProfile?.city, 'Кызылорда');
      expect(storage.access, 'access-test');
      expect(storage.refresh, 'refresh-test');
      expect(adapter.paths, ['/auth/register/', '/auth/me/']);
    },
  );

  test('failed login does not try to refresh an old token', () async {
    final storage = _MemoryTokenStorage()
      ..access = 'stale-access'
      ..refresh = 'stale-refresh';
    final adapter = _AuthAdapter(loginStatus: 401);
    final client = ApiClient(
      storage,
      client: Dio(BaseOptions(baseUrl: 'https://test.invalid/api'))
        ..httpClientAdapter = adapter,
    );
    final container = ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(storage),
        apiClientProvider.overrideWithValue(client),
      ],
    );
    addTearDown(container.dispose);

    await expectLater(
      container
          .read(authControllerProvider.notifier)
          .login(email: 'person@example.com', password: 'wrong'),
      throwsA(isA<DioException>()),
    );
    expect(adapter.paths, ['/auth/login/']);
    expect(container.read(authControllerProvider).isAuthenticated, isFalse);
  });

  test(
    'saved access token restores profile and logout clears session',
    () async {
      final storage = _MemoryTokenStorage()
        ..access = 'saved-access'
        ..refresh = 'saved-refresh';
      final adapter = _AuthAdapter();
      final client = ApiClient(
        storage,
        client: Dio(BaseOptions(baseUrl: 'https://test.invalid/api'))
          ..httpClientAdapter = adapter,
      );
      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          apiClientProvider.overrideWithValue(client),
        ],
      );
      addTearDown(container.dispose);

      final auth = container.read(authControllerProvider.notifier);
      await auth.init();
      // The app opens before the network answers.
      expect(container.read(authControllerProvider).initialized, isTrue);
      await auth.sessionRestored;
      expect(
        container.read(authControllerProvider).user?.email,
        'person@example.com',
      );
      expect(adapter.paths, ['/auth/me/']);
      expect(storage.cachedUser, contains('person@example.com'));

      await container.read(authControllerProvider.notifier).logout();
      expect(container.read(authControllerProvider).isAuthenticated, isFalse);
      expect(storage.access, isNull);
      expect(storage.refresh, isNull);
      expect(storage.cachedUser, isNull);
    },
  );

  test('a guest with no saved session starts without any request', () async {
    final storage = _MemoryTokenStorage();
    final adapter = _AuthAdapter();
    final container = _container(storage, adapter);
    addTearDown(container.dispose);

    await container.read(authControllerProvider.notifier).init();
    final state = container.read(authControllerProvider);
    expect(state.initialized, isTrue);
    expect(state.isAuthenticated, isFalse);
    expect(adapter.paths, isEmpty);
  });

  test(
    'a cached profile opens the app instantly and survives being offline',
    () async {
      final storage = _MemoryTokenStorage()
        ..access = 'saved-access'
        ..refresh = 'saved-refresh'
        ..cachedUser = jsonEncode({
          'id': 9,
          'email': 'cached@example.com',
          'username': 'cached',
          'active_role': 'provider',
          'is_provider': true,
        });
      final adapter = _AuthAdapter(offline: true);
      final container = _container(storage, adapter);
      addTearDown(container.dispose);

      final auth = container.read(authControllerProvider.notifier);
      await auth.init();
      expect(
        container.read(authControllerProvider).user?.email,
        'cached@example.com',
      );
      expect(
        container.read(authControllerProvider).user?.activeRole,
        'provider',
      );

      await auth.sessionRestored;
      // No network: still signed in with the cached profile, tokens kept.
      expect(
        container.read(authControllerProvider).user?.email,
        'cached@example.com',
      );
      expect(storage.access, 'saved-access');
    },
  );
}

ProviderContainer _container(
  _MemoryTokenStorage storage,
  _AuthAdapter adapter,
) {
  final client = ApiClient(
    storage,
    client: Dio(BaseOptions(baseUrl: 'https://test.invalid/api'))
      ..httpClientAdapter = adapter,
  );
  return ProviderContainer(
    overrides: [
      tokenStorageProvider.overrideWithValue(storage),
      apiClientProvider.overrideWithValue(client),
    ],
  );
}

class _MemoryTokenStorage extends TokenStorage {
  String? access;
  String? refresh;
  String? cachedUser;

  @override
  Future<String?> getCachedUser() async => cachedUser;

  @override
  Future<void> saveCachedUser(String json) async => cachedUser = json;

  @override
  Future<void> saveTokens({
    required String access,
    required String refresh,
  }) async {
    this.access = access;
    this.refresh = refresh;
  }

  @override
  Future<String?> getAccess() async => access;

  @override
  Future<String?> getRefresh() async => refresh;

  @override
  Future<void> clear() async {
    access = null;
    refresh = null;
    cachedUser = null;
  }
}

class _AuthAdapter implements HttpClientAdapter {
  _AuthAdapter({this.loginStatus = 200, this.offline = false});
  final int loginStatus;
  final bool offline;
  final paths = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    paths.add(options.path);
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    final status = options.path == '/auth/login/' ? loginStatus : 200;
    final body = options.path == '/auth/me/'
        ? {
            'id': 9,
            'email': 'person@example.com',
            'username': 'person',
            'first_name': 'Test',
            'last_name': 'Person',
            'phone': '+77001234567',
            'active_role': 'customer',
            'is_customer': true,
            'is_provider': false,
            'customer_profile': {
              'default_address': '',
              'city': 'Кызылорда',
              'notes': '',
            },
          }
        : options.path == '/auth/login/' && loginStatus != 200
        ? {'detail': 'Invalid credentials'}
        : {'access': 'access-test', 'refresh': 'refresh-test'};
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
