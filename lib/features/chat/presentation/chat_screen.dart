import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../auth/data/auth_controller.dart';
import '../data/chat_repository.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final int conversationId;
  final String title;
  const ChatScreen({super.key, required this.conversationId, required this.title});
  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  List<ChatMessageModel> _messages = [];
  bool _loading = true;
  String? _error;
  WebSocketChannel? _channel;

  @override
  void initState() {
    super.initState();
    _load();
    _connectWs();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final msgs = await ref.read(chatRepositoryProvider).getMessages(widget.conversationId);
      setState(() { _messages = msgs; _loading = false; });
      _scrollToEnd();
    } catch (e) {
      setState(() { _error = friendlyApiError(e); _loading = false; });
    }
  }

  Future<void> _connectWs() async {
    try {
      _channel = await ref.read(chatRepositoryProvider).connect(widget.conversationId);
      _channel?.stream.listen((event) {
        try {
          final data = jsonDecode(event as String) as Map<String, dynamic>;
          final myId = ref.read(authControllerProvider).user?.id ?? 0;
          final msg = ChatMessageModel.fromJson(data, myUserId: myId);
          if (!mounted) return;
          setState(() {
            final exists = _messages.any((m) => m.id == msg.id);
            if (!exists) _messages = [..._messages, msg];
          });
          _scrollToEnd();
        } catch (_) {}
      });
    } catch (_) {
      // WebSocket unavailable; REST still works.
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent + 80);
    });
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    _ctrl.clear();
    try {
      // send via REST (reliable) and also WS if connected
      final msg = await ref.read(chatRepositoryProvider).sendMessage(widget.conversationId, text);
      setState(() {
        if (!_messages.any((m) => m.id == msg.id)) _messages = [..._messages, msg];
      });
      _scrollToEnd();
      // also try ws (backend broadcasts on REST save too; but this is harmless)
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    _channel?.sink.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const LoadingView()
                : _error != null
                    ? ErrorView(message: _error!, onRetry: _load)
                    : _messages.isEmpty
                        ? const EmptyView(icon: Icons.forum_outlined, title: 'Пока нет сообщений', subtitle: 'Напишите первое сообщение.')
                        : ListView.builder(
                            controller: _scroll,
                            padding: const EdgeInsets.all(16),
                            itemCount: _messages.length,
                            itemBuilder: (context, i) {
                              final m = _messages[i];
                              final mine = m.isMine;
                              return Align(
                                alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                                  decoration: BoxDecoration(
                                    color: mine ? AppColors.primary : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: mine ? null : Border.all(color: AppColors.border),
                                  ),
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(m.text, style: TextStyle(color: mine ? Colors.white : AppColors.text)),
                                    const SizedBox(height: 4),
                                    Text(_time(m.createdAt), style: TextStyle(fontSize: 11, color: mine ? Colors.white70 : AppColors.muted)),
                                  ]),
                                ),
                              );
                            },
                          ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(children: [
                Expanded(child: TextField(
                  controller: _ctrl,
                  decoration: const InputDecoration(hintText: 'Сообщение...'),
                  onSubmitted: (_) => _send(),
                )),
                const SizedBox(width: 8),
                IconButton.filled(onPressed: _send, icon: const Icon(Icons.send_rounded)),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  String _time(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return '';
    return '${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}';
  }
}
