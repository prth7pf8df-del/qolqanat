import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/app_config.dart';
import '../storage/token_storage.dart';
import '../../l10n/l10n.dart';

class ApiClient {
  ApiClient(this._tokenStorage, {this.onSessionExpired, Dio? client}) {
    dio =
        client ??
        Dio(
          BaseOptions(
            baseUrl: AppConfig.apiBaseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 20),
            headers: {'Content-Type': 'application/json'},
          ),
        );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Lets the backend answer in the app's language where it can
          // (validation messages, AI replies).
          options.headers['Accept-Language'] = AppL10n.current.localeName;
          final token = await _tokenStorage.getAccess();
          final retriedAsGuest =
              options.extra['authRetry'] == true &&
              !options.headers.containsKey('Authorization');
          if (token != null && token.isNotEmpty && !retriedAsGuest) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final path = error.requestOptions.path;
          final authEntry =
              path.contains('/auth/login/') ||
              path.contains('/auth/register/') ||
              path.contains('/auth/refresh/');
          final retried = error.requestOptions.extra['authRetry'] == true;
          if (error.response?.statusCode == 401 && !authEntry && !retried) {
            final refreshResult = await _tryRefresh();
            if (refreshResult == true) {
              final token = await _tokenStorage.getAccess();
              final options = error.requestOptions;
              options.extra['authRetry'] = true;
              options.headers['Authorization'] = 'Bearer $token';
              try {
                return handler.resolve(await dio.fetch(options));
              } catch (_) {
                return handler.next(error);
              }
            } else if (refreshResult == false) {
              await onSessionExpired?.call();
              // Public endpoints (catalogue, profiles, reviews) still work
              // for a guest, so retry once without the dead token.
              final options = error.requestOptions;
              options.extra['authRetry'] = true;
              options.headers.remove('Authorization');
              try {
                return handler.resolve(await dio.fetch(options));
              } catch (_) {
                return handler.next(error);
              }
            }
          }
          handler.next(error);
        },
      ),
    );
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          responseBody: false,
          requestBody: false,
          requestHeader: false,
          responseHeader: false,
        ),
      );
    }
  }

  late final Dio dio;
  final TokenStorage _tokenStorage;
  final Future<void> Function()? onSessionExpired;
  Future<bool?>? _refreshing;

  Future<bool?> refreshAccess() => _tryRefresh();

  Future<bool?> _tryRefresh() {
    _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);
    return _refreshing!;
  }

  Future<bool?> _doRefresh() async {
    final refresh = await _tokenStorage.getRefresh();
    if (refresh == null || refresh.isEmpty) return false;
    try {
      final res = await Dio(
        BaseOptions(
          baseUrl: AppConfig.apiBaseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 20),
        ),
      ).post('/auth/refresh/', data: {'refresh': refresh});
      final access = res.data['access'] as String?;
      final newRefresh = res.data['refresh'] as String? ?? refresh;
      if (access == null || access.isEmpty) return false;
      await _tokenStorage.saveTokens(access: access, refresh: newRefresh);
      return true;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 400 || status == 401) {
        await _tokenStorage.clear();
        return false;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});
  @override
  String toString() => message;
}

String friendlyApiError(Object e) {
  final l10n = AppL10n.current;
  if (e is DioException) {
    final data = e.response?.data;
    if (data is Map) {
      if (data['detail'] != null) return data['detail'].toString();
      final messages = <String>[];
      data.forEach((key, value) {
        if (value is List && value.isNotEmpty) {
          messages.add(value.first.toString());
        } else if (value is String) {
          messages.add(value);
        }
      });
      if (messages.isNotEmpty) return messages.join('\n');
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return l10n.errorTimeout;
    }
    if (e.type == DioExceptionType.connectionError) {
      return l10n.errorConnection;
    }
    if ((e.response?.statusCode ?? 0) >= 500) {
      return l10n.errorServer;
    }
    if (e.response?.statusCode == 401) return l10n.errorUnauthorized;
    return l10n.errorGeneric;
  }
  return e.toString().replaceFirst('Exception: ', '');
}
