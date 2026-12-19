import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_client.dart';
import '../../../l10n/l10n.dart';
import 'notifications_repository.dart';

const _channelId = 'qolqanat_updates';
const _channelName = 'Qolqanat updates';

String notificationRouteFor(Map<String, dynamic> data) {
  final conversationId = int.tryParse('${data['conversation_id'] ?? ''}');
  if (conversationId != null) {
    final query = Uri(
      queryParameters: {'title': data['title']?.toString() ?? AppL10n.current.chat},
    ).query;
    return '/chat/$conversationId?$query';
  }
  final orderId = int.tryParse('${data['order_id'] ?? ''}');
  if (orderId != null) return '/order/$orderId';
  return '/notifications';
}

@pragma('vm:entry-point')
Future<void> qolqanatFirebaseBackgroundHandler(RemoteMessage message) async {
  if (!Platform.isAndroid) return;
  await Firebase.initializeApp();
  // Notification payloads are displayed by Android while the app is in background.
  // Keep this handler top-level so the Flutter engine can invoke it in its isolate.
}

class PushNotificationService {
  PushNotificationService(this._api, this._router)
    : _notifications = FlutterLocalNotificationsPlugin();

  final ApiClient _api;
  final GoRouter _router;
  final FlutterLocalNotificationsPlugin _notifications;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<RemoteMessage>? _openedSubscription;
  StreamSubscription<String>? _tokenSubscription;
  String? _currentToken;
  Map<String, dynamic>? _pendingNavigation;
  bool _authenticated = false;
  bool _initialized = false;
  bool _permissionRequested = false;
  Future<void>? _initializing;

  Future<void> initialize() {
    if (!Platform.isAndroid || _initialized) return Future<void>.value();
    return _initializing ??= _initialize().whenComplete(() {
      _initializing = null;
    });
  }

  Future<void> _initialize() async {
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(qolqanatFirebaseBackgroundHandler);
      await _initializeLocalNotifications();

      _foregroundSubscription = FirebaseMessaging.onMessage.listen(
        _showForegroundNotification,
      );
      _openedSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
        (message) => _openOrQueue(message.data),
      );
      _tokenSubscription = FirebaseMessaging.instance.onTokenRefresh.listen((
        token,
      ) {
        final previous = _currentToken;
        _currentToken = token;
        if (_authenticated) {
          unawaited(_registerToken(token, previousToken: previous));
        }
      });

      _currentToken = await FirebaseMessaging.instance.getToken();
      final initialMessage = await FirebaseMessaging.instance
          .getInitialMessage();
      if (initialMessage != null) _openOrQueue(initialMessage.data);
      _initialized = true;
    } catch (error) {
      // A missing/incorrect Firebase Console configuration must not prevent app startup.
      debugPrint('Push notifications are unavailable (${error.runtimeType}).');
    }
  }

  Future<void> setAuthenticated(bool value) async {
    _authenticated = value;
    if (!value) return;
    try {
      if (!_initialized) await initialize();
      if (!_initialized) return;
      if (!_permissionRequested) {
        await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
        _permissionRequested = true;
      }
      final token = _currentToken;
      if (token != null) await _registerToken(token);
      final pending = _pendingNavigation;
      if (pending != null) {
        _pendingNavigation = null;
        _navigate(pending);
      }
    } catch (error) {
      debugPrint('Push notifications are unavailable (${error.runtimeType}).');
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload == null) return;
        try {
          _openOrQueue((jsonDecode(payload) as Map).cast<String, dynamic>());
        } catch (_) {
          _openOrQueue(const {});
        }
      },
    );
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: 'Order, chat, and account updates',
        importance: Importance.high,
      ),
    );
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final title =
        message.notification?.title ?? message.data['title']?.toString();
    final body = message.notification?.body ?? message.data['body']?.toString();
    if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
      return;
    }
    await _notifications.show(
      message.hashCode,
      title ?? _channelName,
      body ?? '',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'Order, chat, and account updates',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  Future<void> _registerToken(String token, {String? previousToken}) async {
    try {
      await NotificationsRepository(
        _api,
      ).registerDeviceToken(token, previousToken: previousToken);
    } catch (error) {
      debugPrint('FCM device registration failed (${error.runtimeType}).');
    }
  }

  void _openOrQueue(Map<String, dynamic> data) {
    if (!_authenticated) {
      _pendingNavigation = data;
      return;
    }
    _navigate(data);
  }

  void _navigate(Map<String, dynamic> data) {
    _router.push(notificationRouteFor(data));
  }

  Future<void> dispose() async {
    await _foregroundSubscription?.cancel();
    await _openedSubscription?.cancel();
    await _tokenSubscription?.cancel();
  }
}
