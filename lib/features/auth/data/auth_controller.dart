import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import '../../../l10n/l10n.dart';
import 'auth_models.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());
final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(
    ref.watch(tokenStorageProvider),
    onSessionExpired: () =>
        ref.read(authControllerProvider.notifier).sessionExpired(),
  ),
);

class AuthState {
  final AppUser? user;
  final bool isLoading;
  final bool initialized;
  final String? error;
  const AuthState({
    this.user,
    this.isLoading = false,
    this.initialized = false,
    this.error,
  });

  AuthState copyWith({
    AppUser? user,
    bool? isLoading,
    bool? initialized,
    String? error,
    bool clearError = false,
    bool clearUser = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      initialized: initialized ?? this.initialized,
      error: clearError ? null : (error ?? this.error),
    );
  }

  bool get isAuthenticated => user != null;
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this.ref) : super(const AuthState());
  final Ref ref;

  ApiClient get _api => ref.read(apiClientProvider);
  TokenStorage get _storage => ref.read(tokenStorageProvider);
  static Future<void>? _googleInitialization;

  /// Starts the session from local storage only, so the splash screen never
  /// waits on the network. A guest (no tokens) enters at once. A returning
  /// user enters with the cached profile while `/auth/me/` refreshes it in
  /// the background; an expired session is handled by the API client.
  Future<void> init() async {
    if (state.initialized || state.isLoading) return;
    state = state.copyWith(isLoading: true);
    AppUser? cached;
    var hasSession = false;
    try {
      final access = await _storage.getAccess();
      final refresh = await _storage.getRefresh();
      hasSession =
          (access != null && access.isNotEmpty) ||
          (refresh != null && refresh.isNotEmpty);
      if (hasSession) cached = _decodeUser(await _storage.getCachedUser());
    } catch (_) {
      hasSession = false;
    }
    state = AuthState(user: cached, initialized: true);
    if (hasSession) {
      _restoring = _restoreSession();
      unawaited(_restoring);
    }
  }

  Future<void>? _restoring;

  /// Completes when the background profile refresh started by [init] ends.
  Future<void> get sessionRestored => _restoring ?? Future<void>.value();

  /// Fetches the profile for a stored session. Network failures keep the
  /// cached profile; only a rejected refresh token signs the person out.
  Future<void> _restoreSession() async {
    try {
      var access = await _storage.getAccess();
      if (access == null || access.isEmpty) {
        final refreshed = await _api.refreshAccess();
        if (refreshed == false) {
          await sessionExpired();
          return;
        }
        access = await _storage.getAccess();
        if (access == null || access.isEmpty) return;
      }
      final res = await _api.dio.get('/auth/me/');
      await _setUser(res.data);
    } catch (_) {
      // Offline or server error: stay on the cached profile and try again
      // on the next request or launch.
    }
  }

  AppUser? _decodeUser(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> _setUser(dynamic data, {bool initialized = true}) async {
    final user = AppUser.fromJson(data as Map<String, dynamic>);
    state = state.copyWith(
      user: user,
      isLoading: false,
      initialized: initialized,
      clearError: true,
    );
    try {
      await _storage.saveCachedUser(jsonEncode(data));
    } catch (_) {}
  }

  Future<void> login({required String email, required String password}) async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await _api.dio.post(
        '/auth/login/',
        data: {'email': email, 'password': password},
      );
      await _saveTokens(res.data);
      final me = await _api.dio.get('/auth/me/');
      await _setUser(me.data);
    } catch (e) {
      await _storage.clear();
      state = state.copyWith(isLoading: false, error: friendlyApiError(e));
      rethrow;
    }
  }

  Future<void> loginWithGoogle() async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      if (AppConfig.googleWebClientId.isEmpty) {
        throw ApiException(AppL10n.current.errorGoogleNotConfigured);
      }
      _googleInitialization ??= GoogleSignIn.instance.initialize(
        serverClientId: AppConfig.googleWebClientId,
      );
      await _googleInitialization;
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw ApiException(AppL10n.current.errorGoogleNoToken);
      }
      final response = await _api.dio.post(
        '/auth/google/',
        data: {'id_token': idToken},
      );
      await _saveTokens(response.data);
      final profile = await _api.dio.get('/auth/me/');
      await _setUser(profile.data);
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        state = state.copyWith(isLoading: false, clearError: true);
        return;
      }
      state = state.copyWith(
        isLoading: false,
        error: AppL10n.current.errorGoogleFailed,
      );
      rethrow;
    } catch (error) {
      await _storage.clear();
      state = state.copyWith(isLoading: false, error: friendlyApiError(error));
      rethrow;
    }
  }

  Future<void> register({
    required String email,
    required String username,
    required String firstName,
    required String lastName,
    required String phone,
    required String password,
    required String passwordConfirm,
    required String role,
  }) async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await _api.dio.post(
        '/auth/register/',
        data: {
          'email': email,
          'username': username,
          'first_name': firstName,
          'last_name': lastName,
          'phone': phone,
          'password': password,
          'password_confirm': passwordConfirm,
          'role': role,
        },
      );
      await _saveTokens(res.data);
      final profile = await _api.dio.get('/auth/me/');
      await _setUser(profile.data);
    } catch (e) {
      await _storage.clear();
      state = state.copyWith(isLoading: false, error: friendlyApiError(e));
      rethrow;
    }
  }

  Future<void> _saveTokens(dynamic data) async {
    if (data is! Map ||
        data['access'] is! String ||
        data['refresh'] is! String) {
      throw FormatException(AppL10n.current.errorNoTokens);
    }
    await _storage.saveTokens(access: data['access'], refresh: data['refresh']);
  }

  Future<void> sessionExpired() async {
    await _storage.clear();
    state = AuthState(
      initialized: true,
      error: AppL10n.current.errorSessionExpired,
    );
  }

  Future<void> logout() async {
    if (Platform.isAndroid && Firebase.apps.isNotEmpty) {
      try {
        final token = await FirebaseMessaging.instance.getToken();
        if (token != null) {
          await _api.dio.delete(
            '/device-tokens/',
            data: {
              'token': token,
              'device_id': await _storage.getOrCreateDeviceId(),
            },
          );
        }
      } catch (_) {
        // Local logout remains available if FCM or the API is unavailable.
      }
    }
    final refresh = await _storage.getRefresh();
    if (refresh != null && refresh.isNotEmpty) {
      try {
        await _api.dio.post('/auth/logout/', data: {'refresh': refresh});
      } catch (_) {
        // Local logout remains available when the device is offline.
      }
    }
    await _storage.clear();
    state = const AuthState(initialized: true);
  }

  /// Permanently deletes the signed-in account on the server, then clears the
  /// local session. Throws if the server refuses, so the caller can show it.
  Future<void> deleteAccount() async {
    if (Platform.isAndroid && Firebase.apps.isNotEmpty) {
      try {
        await FirebaseMessaging.instance.deleteToken();
      } catch (_) {
        // The server drops this account's device tokens anyway.
      }
    }
    final refresh = await _storage.getRefresh();
    await _api.dio.delete(
      '/auth/me/',
      data: {if (refresh != null && refresh.isNotEmpty) 'refresh': refresh},
    );
    await _storage.clear();
    state = const AuthState(initialized: true);
  }

  Future<void> refreshMe() async {
    try {
      final res = await _api.dio.get('/auth/me/');
      await _setUser(res.data);
    } catch (_) {}
  }

  Future<void> switchRole(String role) async {
    final res = await _api.dio.post('/auth/switch-role/', data: {'role': role});
    await _setUser(res.data);
  }

  Future<void> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? city,
    String? defaultAddress,
  }) async {
    final data = <String, dynamic>{};
    if (firstName != null) data['first_name'] = firstName;
    if (lastName != null) data['last_name'] = lastName;
    if (phone != null) data['phone'] = phone;
    if (city != null) data['city'] = city;
    if (defaultAddress != null) data['default_address'] = defaultAddress;
    final res = await _api.dio.patch('/auth/me/', data: data);
    await _setUser(res.data);
  }

  Future<void> updateProviderProfile(Map<String, dynamic> data) async {
    await _api.dio.patch('/auth/provider-profile/me/', data: data);
    await refreshMe();
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref),
);
