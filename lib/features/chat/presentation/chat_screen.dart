import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../../core/network/api_client.dart';
import '../../../ds/components.dart';
import '../../../ds/tokens.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../auth/data/auth_controller.dart';
import '../data/chat_repository.dart';
import '../../../l10n/l10n.dart';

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
      final msg = await ref.read(chatRepositoryProvider).sendMessage(widget.conversationId, text);
      setState(() {
        if (!_messages.any((m) => m.id == msg.id)) _messages = [..._messages, msg];
      });
      _scrollToEnd();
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
    const c = QColors.light;
    return Scaffold(
      backgroundColor: c.surface50,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            QAvatar(name: widget.title, size: 38),
            const SizedBox(width: 10),
            Expanded(child: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: QType.titleS)),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const LoadingView()
                : _error != null
                    ? ErrorView(message: _error!, onRetry: _load)
                    : _messages.isEmpty
                        ? EmptyView(icon: LucideIcons.messagesSquare, title: context.l10n.chatEmptyTitle, subtitle: context.l10n.chatEmptySubtitle)
                        : ListView.builder(
                            controller: _scroll,
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                            itemCount: _messages.length,
                            itemBuilder: (context, i) {
                              final m = _messages[i];
                              final mine = m.isMine;
                              final grouped = i + 1 < _messages.length && _messages[i + 1].isMine == mine;
                              return Align(
                                alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                                child: Container(
                                  margin: EdgeInsets.only(bottom: grouped ? 4 : 12),
                                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                                  constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.76),
                                  decoration: BoxDecoration(
                                    color: mine ? c.forest : c.surface0,
                                    borderRadius: BorderRadius.only(
                                      topLeft: const Radius.circular(18),
                                      topRight: const Radius.circular(18),
                                      bottomLeft: Radius.circular(mine || grouped ? 18 : 6),
                                      bottomRight: Radius.circular(!mine || grouped ? 18 : 6),
                                    ),
                                    border: mine ? null : Border.all(color: c.line),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        widthFactor: 1,
                                        child: Text(m.text, style: QType.bodyL.copyWith(color: mine ? Colors.white : c.ink, fontSize: 15)),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(_time(m.createdAt), style: QType.caption.copyWith(fontSize: 10.5, color: mine ? const Color(0xB3FFFFFF) : c.inkSubtle)),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
          ),
          Container(
            decoration: BoxDecoration(color: c.surface0, border: Border(top: BorderSide(color: c.line))),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        decoration: InputDecoration(
                          hintText: context.l10n.messageHint,
                          filled: true,
                          fillColor: c.surface50,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(QRadius.lg), borderSide: BorderSide.none),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(QRadius.lg), borderSide: BorderSide.none),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(QRadius.lg), borderSide: BorderSide(color: c.brand)),
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton.filled(
                      tooltip: context.l10n.send,
                      onPressed: _send,
                      style: IconButton.styleFrom(backgroundColor: c.brand, fixedSize: const Size(48, 48)),
                      icon: const Icon(LucideIcons.arrowUp),
                    ),
                  ],
                ),
              ),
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
