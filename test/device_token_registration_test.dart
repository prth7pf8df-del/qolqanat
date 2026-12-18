import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qolqanat/core/network/api_client.dart';
import 'package:qolqanat/core/storage/token_storage.dart';
import 'package:qolqanat/features/notifications/data/notifications_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'registers FCM token with stable device id and no null refresh token',
    () async {
      final storage = _MemoryTokenStorage();
      final adapter = _CaptureAdapter();
      final api = ApiClient(
        storage,
        client: Dio(BaseOptions(baseUrl: 'https://test.invalid/api'))
          ..httpClientAdapter = adapter,
      );

      await NotificationsRepository(
        api,
        storage: storage,
      ).registerDeviceToken('fcm-token');

      expect(adapter.requestData, {
        'token': 'fcm-token',
        'device_id': 'stable-device',
        'platform': 'android',
      });
    },
  );
}

class _MemoryTokenStorage extends TokenStorage {
  @override
  Future<String?> getAccess() async => null;

  @override
  Future<String?> getRefresh() async => null;

  @override
  Future<String> getOrCreateDeviceId() async => 'stable-device';
}

class _CaptureAdapter implements HttpClientAdapter {
  Map<String, dynamic>? requestData;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = <int>[];
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        bytes.addAll(chunk);
      }
    }
    requestData = (jsonDecode(utf8.decode(bytes)) as Map)
        .cast<String, dynamic>();
    return ResponseBody.fromString(
      '{}',
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
