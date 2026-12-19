import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:math';

class TokenStorage {
  static const _storage = FlutterSecureStorage();
  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';
  static const _deviceIdKey = 'push_device_id';
  static const _cachedUserKey = 'cached_user';

  Future<void> saveTokens({
    required String access,
    required String refresh,
  }) async {
    await _storage.write(key: _accessKey, value: access);
    await _storage.write(key: _refreshKey, value: refresh);
  }

  Future<String?> getAccess() => _storage.read(key: _accessKey);
  Future<String?> getRefresh() => _storage.read(key: _refreshKey);

  /// The last `/auth/me/` response, so a returning user opens the app
  /// instantly instead of waiting on the network. Kept in secure storage
  /// because it holds the email and phone number.
  Future<String?> getCachedUser() => _storage.read(key: _cachedUserKey);
  Future<void> saveCachedUser(String json) =>
      _storage.write(key: _cachedUserKey, value: json);

  Future<String> getOrCreateDeviceId() async {
    final existing = await _storage.read(key: _deviceIdKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final random = Random.secure();
    final value = List<int>.generate(
      16,
      (_) => random.nextInt(256),
    ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    await _storage.write(key: _deviceIdKey, value: value);
    return value;
  }

  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _cachedUserKey);
  }
}
