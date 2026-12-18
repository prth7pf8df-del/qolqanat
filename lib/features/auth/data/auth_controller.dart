import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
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

  Future<void> init() async {
    if (state.initialized || state.isLoading) return;
    state = state.copyWith(isLoading: true);
    try {
      var access = await _storage.getAccess();
      final refresh = await _storage.getRefresh();
      if ((access == null || access.isEmpty) && refresh != null) {
        if (await _api.refreshAccess() == true) {
          access = await _storage.getAccess();
        }
      }
      if (access == null || access.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          initialized: true,
          clearUser: true,
        );
        return;
      }
      final res = await _api.dio.get('/auth/me/');
      state = state.copyWith(
        user: AppUser.fromJson(res.data),
        isLoading: false,
        initialized: true,
        clearError: true,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        initialized: true,
        clearUser: true,
      );
    }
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
      state = state.copyWith(
        user: AppUser.fromJson(me.data),
        isLoading: false,
        initialized: true,
      );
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
        throw ApiException(
          'Google Sign-In is not configured for this build.',
        );
      }
      _googleInitialization ??= GoogleSignIn.instance.initialize(
        serverClientId: AppConfig.googleWebClientId,
      );
      await _googleInitialization;
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw ApiException('Google did not return an ID token.');
      }
      final response = await _api.dio.post(
        '/auth/google/',
        data: {'id_token': idToken},
      );
      await _saveTokens(response.data);
      final profile = await _api.dio.get('/auth/me/');
      state = state.copyWith(
        user: AppUser.fromJson(profile.data),
        isLoading: false,
        initialized: true,
      );
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        state = state.copyWith(isLoading: false, clearError: true);
        return;
      }
      state = state.copyWith(
        isLoading: false,
        error: 'Google Sign-In failed. Please try again.',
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
      state = state.copyWith(
        user: AppUser.fromJson(profile.data),
        isLoading: false,
        initialized: true,
      );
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
      throw const FormatException('Сервер не вернул токены авторизации.');
    }
    await _storage.saveTokens(access: data['access'], refresh: data['refresh']);
  }

  Future<void> sessionExpired() async {
    await _storage.clear();
    state = const AuthState(
      initialized: true,
      error: 'Сессия завершена. Войдите снова.',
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

  Future<void> refreshMe() async {
    try {
      final res = await _api.dio.get('/auth/me/');
      state = state.copyWith(user: AppUser.fromJson(res.data));
    } catch (_) {}
  }

  Future<void> switchRole(String role) async {
    final res = await _api.dio.post('/auth/switch-role/', data: {'role': role});
    state = state.copyWith(user: AppUser.fromJson(res.data));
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
    state = state.copyWith(user: AppUser.fromJson(res.data));
  }

  Future<void> updateProviderProfile(Map<String, dynamic> data) async {
    await _api.dio.patch('/auth/provider-profile/me/', data: data);
    await refreshMe();
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref),
);
