import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/auth_controller.dart';

class AppNotification {
  final int id; final String title; final String body; final String type; final bool isRead; final String createdAt; final Map<String, dynamic> data;
  AppNotification({required this.id, required this.title, required this.body, required this.type, required this.isRead, required this.createdAt, required this.data});
  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
    id: j['id'], title: j['title'] ?? '', body: j['body'] ?? '', type: j['type'] ?? '', isRead: j['is_read'] ?? false,
    createdAt: j['created_at'] ?? '', data: (j['data'] as Map?)?.cast<String, dynamic>() ?? {},
  );
}

class NotificationsRepository {
  NotificationsRepository(this._api); final ApiClient _api;
  Future<List<AppNotification>> getNotifications() async {
    final res = await _api.dio.get('/notifications/');
    final list = _unwrapList(res.data);
    return list.map((e) => AppNotification.fromJson(e)).toList();
  }
  Future<void> markRead(int id) async { await _api.dio.post('/notifications/$id/read/'); }
  Future<void> markAllRead() async { await _api.dio.post('/notifications/read-all/'); }
  Future<void> registerDeviceToken(String token) async {
    await _api.dio.post('/device-tokens/', data: {'token': token, 'platform': 'android'});
  }
}
List<dynamic> _unwrapList(dynamic d){ if(d is List) return d; if(d is Map && d['results'] is List) return d['results']; return []; }
final notificationsRepositoryProvider = Provider<NotificationsRepository>((ref) => NotificationsRepository(ref.watch(apiClientProvider)));
final notificationsProvider = FutureProvider.autoDispose<List<AppNotification>>((ref) => ref.watch(notificationsRepositoryProvider).getNotifications());
