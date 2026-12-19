import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/auth_controller.dart';
import '../../../l10n/l10n.dart';

class ConversationModel {
  final int id;
  final int orderId;
  final String otherName;
  final String? lastMessage;
  final String? lastMessageAt;
  final int unreadCount;
  ConversationModel({
    required this.id,
    required this.orderId,
    required this.otherName,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = 0,
  });
  factory ConversationModel.fromJson(
    Map<String, dynamic> j, {
    required int myUserId,
  }) {
    final customerName = j['customer_name'] ?? '';
    final providerName = j['provider_name'] ?? '';
    final isCustomer = j['customer'] == myUserId;
    final last = j['last_message'] as Map?;
    return ConversationModel(
      id: j['id'],
      orderId: j['order_id'] ?? j['order'] ?? 0,
      otherName: isCustomer
          ? (providerName.isNotEmpty ? providerName : AppL10n.current.roleProvider)
          : (customerName.isNotEmpty ? customerName : AppL10n.current.roleCustomer),
      lastMessage: last?['text']?.toString(),
      lastMessageAt: last?['created_at']?.toString(),
      unreadCount: j['unread_count'] ?? 0,
    );
  }
}

class ChatMessageModel {
  final int id;
  final int senderId;
  final String senderName;
  final String text;
  final String createdAt;
  final bool isMine;
  ChatMessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.createdAt,
    required this.isMine,
  });
  factory ChatMessageModel.fromJson(
    Map<String, dynamic> j, {
    required int myUserId,
  }) => ChatMessageModel(
    id: j['id'],
    senderId: j['sender'] ?? 0,
    senderName: j['sender_name'] ?? '',
    text: j['text'] ?? '',
    createdAt: j['created_at'] ?? '',
    isMine: j['is_mine'] ?? (j['sender'] == myUserId),
  );
}

class ChatRepository {
  ChatRepository(this._api, this._ref);
  final ApiClient _api;
  final Ref _ref;

  Future<List<ConversationModel>> getConversations() async {
    final res = await _api.dio.get('/conversations/');
    final me = _ref.read(authControllerProvider).user?.id ?? 0;
    final list = _unwrapList(res.data);
    return list
        .map((e) => ConversationModel.fromJson(e, myUserId: me))
        .toList();
  }

  Future<List<ChatMessageModel>> getMessages(int conversationId) async {
    final res = await _api.dio.get('/conversations/$conversationId/messages/');
    final me = _ref.read(authControllerProvider).user?.id ?? 0;
    final list = _unwrapList(res.data);
    return list.map((e) => ChatMessageModel.fromJson(e, myUserId: me)).toList();
  }

  Future<ChatMessageModel> sendMessage(int conversationId, String text) async {
    final res = await _api.dio.post(
      '/conversations/$conversationId/messages/',
      data: {'text': text},
    );
    final me = _ref.read(authControllerProvider).user?.id ?? 0;
    return ChatMessageModel.fromJson(res.data, myUserId: me);
  }

  Future<WebSocketChannel?> connect(int conversationId) async {
    final token = await _ref.read(tokenStorageProvider).getAccess();
    if (token == null) return null;
    final uri = Uri.parse(
      '${AppConfig.wsBaseUrl}/chat/$conversationId/?token=$token',
    );
    return WebSocketChannel.connect(uri);
  }
}

List<dynamic> _unwrapList(dynamic data) {
  if (data is List) return data;
  if (data is Map && data['results'] is List) return data['results'] as List;
  return [];
}

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepository(ref.watch(apiClientProvider), ref),
);
final conversationsProvider =
    FutureProvider.autoDispose<List<ConversationModel>>(
      (ref) => ref.watch(chatRepositoryProvider).getConversations(),
    );
