import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import 'auth_models.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient(ref.watch(tokenStorageProvider)));

class AuthState {
  final AppUser? user;
  final bool isLoading;
  final bool initialized;
  final String? error;
  const AuthState({this.user, this.isLoading = false, this.initialized = false, this.error});

  AuthState copyWith({AppUser? user, bool? isLoading, bool? initialized, String? error, bool clearError = false, bool clearUser = false}) {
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

  Future<void> init() async {
    state = state.copyWith(isLoading: true);
    try {
      final access = await _storage.getAccess();
      if (access == null) {
        state = state.copyWith(isLoading: false, initialized: true, clearUser: true);
        return;
      }
      final res = await _api.dio.get('/auth/me/');
      state = state.copyWith(user: AppUser.fromJson(res.data), isLoading: false, initialized: true, clearError: true);
    } catch (_) {
      await _storage.clear();
      state = state.copyWith(isLoading: false, initialized: true, clearUser: true);
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await _api.dio.post('/auth/login/', data: {'email': email, 'password': password});
      await _storage.saveTokens(access: res.data['access'], refresh: res.data['refresh']);
      final me = await _api.dio.get('/auth/me/');
      state = state.copyWith(user: AppUser.fromJson(me.data), isLoading: false, initialized: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: friendlyApiError(e));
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
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await _api.dio.post('/auth/register/', data: {
        'email': email,
        'username': username,
        'first_name': firstName,
        'last_name': lastName,
        'phone': phone,
        'password': password,
        'password_confirm': passwordConfirm,
        'role': role,
      });
      await _storage.saveTokens(access: res.data['access'], refresh: res.data['refresh']);
      state = state.copyWith(user: AppUser.fromJson(res.data['user']), isLoading: false, initialized: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: friendlyApiError(e));
      rethrow;
    }
  }

  Future<void> logout() async {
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

  Future<void> updateProfile({String? firstName, String? lastName, String? phone, String? city, String? defaultAddress}) async {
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

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) => AuthController(ref));
