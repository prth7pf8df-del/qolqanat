import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/app_config.dart';
import '../storage/token_storage.dart';

class ApiClient {
  ApiClient(this._tokenStorage) {
    dio = Dio(BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Content-Type': 'application/json'},
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _tokenStorage.getAccess();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final status = error.response?.statusCode;
        final isRefresh = error.requestOptions.path.contains('/auth/refresh/');
        if (status == 401 && !isRefresh) {
          final refreshed = await _tryRefresh();
          if (refreshed) {
            final token = await _tokenStorage.getAccess();
            final opts = error.requestOptions;
            opts.headers['Authorization'] = 'Bearer $token';
            try {
              final response = await dio.fetch(opts);
              return handler.resolve(response);
            } catch (e) {
              return handler.next(error);
            }
          }
        }
        handler.next(error);
      },
    ));

    if (kDebugMode) {
      dio.interceptors.add(LogInterceptor(responseBody: false, requestBody: false));
    }
  }

  late final Dio dio;
  final TokenStorage _tokenStorage;
  Future<bool>? _refreshing;

  Future<bool> _tryRefresh() {
    _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);
    return _refreshing!;
  }

  Future<bool> _doRefresh() async {
    final refresh = await _tokenStorage.getRefresh();
    if (refresh == null || refresh.isEmpty) return false;
    try {
      final res = await Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl))
          .post('/auth/refresh/', data: {'refresh': refresh});
      final access = res.data['access'] as String?;
      final newRefresh = res.data['refresh'] as String? ?? refresh;
      if (access == null) return false;
      await _tokenStorage.saveTokens(access: access, refresh: newRefresh);
      return true;
    } catch (_) {
      await _tokenStorage.clear();
      return false;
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
  if (e is DioException) {
    final data = e.response?.data;
    if (data is Map) {
      // DRF error formats
      if (data['detail'] != null) return data['detail'].toString();
      final messages = <String>[];
      data.forEach((k, v) {
        if (v is List && v.isNotEmpty) {
          messages.add(v.first.toString());
        } else if (v is String) {
          messages.add(v);
        }
      });
      if (messages.isNotEmpty) return messages.join('\n');
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return 'Превышено время ожидания. Проверьте подключение к интернету.';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'Не удалось подключиться к серверу. Проверьте интернет или адрес API.';
    }
    return 'Ошибка сети. Попробуйте ещё раз.';
  }
  return e.toString().replaceFirst('Exception: ', '');
}
