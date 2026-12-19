import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../ds/components.dart';
import '../../../ds/tokens.dart';
import '../../../l10n/l10n.dart';
import '../data/ai_repository.dart';
import 'ai_widgets.dart';
import '../../location/data/location_controller.dart';
import 'price_estimate_screen.dart' show PriceEstimateResult;
import '../../../core/network/api_client.dart';

class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key, this.conversationId});

  /// Opens an earlier AI chat or photo analysis from the history.
  final int? conversationId;
  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final List<Map<String, dynamic>> _messages =
      []; // {role, content, analysis, providers, isError}
  bool _loading = false;
  int? _conversationId;
  String? _historyError;

  @override
  void initState() {
    super.initState();
    if (widget.conversationId != null) _loadHistory(widget.conversationId!);
  }

  Future<void> _loadHistory(int id) async {
    setState(() {
      _loading = true;
      _historyError = null;
    });
    try {
      final conv = await ref.read(aiRepositoryProvider).getConversation(id);
      _conversationId = id;
      final msgs = (conv['messages'] as List? ?? []).map((e) => (e as Map).cast<String, dynamic>());
      setState(() {
        _messages
          ..clear()
          ..addAll(msgs.map(_fromHistory));
      });
    } catch (e) {
      if (mounted) setState(() => _historyError = friendlyApiError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
      _scrollDown();
    }
  }

  /// Turns a stored message into the shape the bubbles use. Photo analyses
  /// and price estimates are stored with their own field names.
  Map<String, dynamic> _fromHistory(Map<String, dynamic> m) {
    final role = m['role'] == 'user' ? 'user' : 'assistant';
    final content = '${m['content'] ?? ''}';
    final data = (m['structured_data'] as Map?)?.cast<String, dynamic>();
    if (role == 'user') {
      return {'role': role, 'content': content == '[Фото проблемы]' ? context.l10n.photoMessage : content, 'photo': content == '[Фото проблемы]'};
    }
    if (data == null || data.isEmpty) return {'role': role, 'content': content};
    if (data['type'] == 'price_estimate') return {'role': role, 'content': '', 'estimate': data};
    final analysis = {
      ...data,
      'category_name': data['category_name'] ?? data['recommended_category'],
      'category_slug': data['category_slug'] ?? data['recommended_category_slug'],
      'safe_actions': data['safe_actions'] ?? data['safe_initial_actions'],
    };
    final text = '${data['reply'] ?? ''}'.isNotEmpty ? '${data['reply']}' : content;
    return {'role': role, 'content': text, 'analysis': analysis};
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _ctrl.text).trim();
    if (text.isEmpty || _loading) return;
    final lang = Localizations.localeOf(context).languageCode;
    _ctrl.clear();
    setState(() {
      _messages.add({'role': 'user', 'content': text});
      _loading = true;
    });
    _scrollDown();
    try {
      final res = await ref
          .read(aiRepositoryProvider)
          .quickAsk(
            text: text,
            language: lang,
            conversationId: _conversationId,
            city: ref.read(locationControllerProvider).city.apiName,
          );
      _conversationId = res['conversation_id'] as int?;
      final analysis = (res['analysis'] as Map?)?.cast<String, dynamic>() ?? {};
      final providers = (res['matched_providers'] as List? ?? []);
      setState(() {
        _messages.add({
          'role': 'assistant',
          'content': analysis['reply'] ?? '',
          'analysis': analysis,
          'providers': providers,
        });
      });
    } catch (e) {
      setState(() {
        _messages.add({
          'role': 'assistant',
          'content': aiErrorText(context, e),
          'isError': true,
        });
      });
    } finally {
      if (mounted) setState(() => _loading = false);
      _scrollDown();
    }
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = QColors.light;
    return Scaffold(
      backgroundColor: c.surface50,
      appBar: AppBar(
        title: Text(l10n.aiAssistant),
        actions: [
          IconButton(
            onPressed: () => context.push('/vision'),
            icon: const Icon(LucideIcons.camera),
            tooltip: l10n.photoAnalysis,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _historyError != null
                ? QMessage(
                    icon: LucideIcons.wifiOff,
                    title: _historyError!,
                    action: l10n.retry,
                    onAction: () => _loadHistory(widget.conversationId!),
                  )
                : _messages.isEmpty && !_loading
                ? _Intro(onPick: _send)
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(
                      QSpace.page,
                      16,
                      QSpace.page,
                      16,
                    ),
                    itemCount: _messages.length + (_loading ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (i >= _messages.length) return const _Typing();
                      return _Bubble(message: _messages[i]);
                    },
                  ),
          ),
          _Composer(controller: _ctrl, loading: _loading, onSend: _send),
        ],
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.onPick});
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = QColors.light;
    final examples = [l10n.aiExample1, l10n.aiExample2, l10n.aiExample3];
    return ListView(
      padding: const EdgeInsets.fromLTRB(QSpace.page, 28, QSpace.page, 16),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.forest,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              LucideIcons.sparkles,
              color: Colors.white,
              size: 26,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(l10n.aiEntryTitle, style: QType.titleL),
        const SizedBox(height: 8),
        Text(
          l10n.aiEntrySubtitle,
          style: QType.bodyL.copyWith(color: c.inkMuted),
        ),
        const SizedBox(height: 24),
        Text(l10n.aiTryAsking, style: QType.titleS.copyWith(color: c.inkMuted)),
        const SizedBox(height: 10),
        for (final e in examples) ...[
          QCard(
            onTap: () => onPick(e),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(LucideIcons.messageCircle, size: 18, color: c.brand),
                const SizedBox(width: 12),
                Expanded(child: Text(e, style: QType.body)),
                Icon(LucideIcons.arrowUpRight, size: 18, color: c.inkSubtle),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 6),
        QCard(
          onTap: () => context.push('/vision'),
          color: c.brandTint,
          border: false,
          shadow: false,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(LucideIcons.camera, color: c.forest),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.photoAnalysis,
                      style: QType.titleS.copyWith(color: c.forest),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.aiPhotoHint,
                      style: QType.caption.copyWith(color: c.forest),
                    ),
                  ],
                ),
              ),
              Icon(LucideIcons.chevronRight, color: c.forest),
            ],
          ),
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});
  final Map<String, dynamic> message;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = QColors.light;
    final isUser = message['role'] == 'user';
    final isError = message['isError'] == true;
    final analysis = (message['analysis'] as Map?)?.cast<String, dynamic>();
    final providers = (message['providers'] as List? ?? []);
    final maxW = MediaQuery.sizeOf(context).width * 0.86;
    final estimate = (message['estimate'] as Map?)?.cast<String, dynamic>();
    if (estimate != null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          constraints: BoxConstraints(maxWidth: maxW),
          child: PriceEstimateResult(result: estimate),
        ),
      );
    }

    final children = <Widget>[
      Text(
        message['content']?.toString() ?? '',
        style: QType.body.copyWith(
          color: isUser ? Colors.white : (isError ? c.danger : c.ink),
          height: 1.45,
        ),
      ),
    ];

    if (analysis != null) {
      if ((analysis['urgency'] ?? '') == 'emergency') {
        children.addAll([
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: c.dangerTint,
              borderRadius: BorderRadius.circular(QRadius.sm),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(LucideIcons.triangleAlert, size: 18, color: c.danger),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.emergencyWarning,
                    style: QType.caption.copyWith(color: c.danger),
                  ),
                ),
              ],
            ),
          ),
        ]);
      }
      final cat = (analysis['category_name'] ?? '').toString();
      final slug = (analysis['category_slug'] ?? '').toString();
      if (cat.isNotEmpty) {
        children.addAll([
          const SizedBox(height: 10),
          QBadge(label: cat, kind: QBadgeKind.neutral, icon: LucideIcons.tag),
        ]);
      }
      final skills = (analysis['required_skills'] as List?) ?? const [];
      if (skills.isNotEmpty) {
        children.addAll([
          const SizedBox(height: 8),
          Text(
            l10n.skillsLabel(skills.join(', ')),
            style: QType.caption.copyWith(color: c.inkMuted),
          ),
        ]);
      }
      final safe = (analysis['safe_actions'] as List?) ?? const [];
      if (safe.isNotEmpty) {
        children.addAll([
          const SizedBox(height: 10),
          Text(l10n.safeActions, style: QType.titleS),
          const SizedBox(height: 4),
          for (final e in safe)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(LucideIcons.check, size: 15, color: c.brand),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$e',
                      style: QType.caption.copyWith(color: c.ink),
                    ),
                  ),
                ],
              ),
            ),
        ]);
      }
      if (slug.isNotEmpty) {
        children.addAll([
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.push(
                '/category/$slug?name=${Uri.encodeComponent(cat)}',
              ),
              icon: const Icon(LucideIcons.search, size: 18),
              label: Text(l10n.findServiceInCategory),
            ),
          ),
        ]);
      }
      final disclaimer = (analysis['disclaimer'] ?? '').toString();
      if (disclaimer.isNotEmpty) {
        children.addAll([
          const SizedBox(height: 10),
          Text(disclaimer, style: QType.caption.copyWith(color: c.inkSubtle)),
        ]);
      }
    }

    if (providers.isNotEmpty) {
      children.addAll([
        const SizedBox(height: 14),
        Text(l10n.matchingProsColon, style: QType.titleS),
        const SizedBox(height: 8),
        for (final p in providers.take(3))
          AiProRow(data: (p as Map).cast<String, dynamic>()),
      ]);
    }

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        constraints: BoxConstraints(maxWidth: maxW),
        decoration: BoxDecoration(
          color: isUser ? c.forest : c.surface0,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 6),
            bottomRight: Radius.circular(isUser ? 6 : 18),
          ),
          border: isUser ? null : Border.all(color: c.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}

class _Typing extends StatelessWidget {
  const _Typing();
  @override
  Widget build(BuildContext context) {
    final c = QColors.light;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: c.surface0,
          border: Border.all(color: c.line),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Semantics(
          label: context.l10n.aiThinking,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: c.brand,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                context.l10n.aiThinking,
                style: QType.caption.copyWith(color: c.inkMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.loading,
    required this.onSend,
  });
  final TextEditingController controller;
  final bool loading;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final c = QColors.light;
    return Container(
      decoration: BoxDecoration(
        color: c.surface0,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  decoration: InputDecoration(
                    hintText: context.l10n.describeProblemHint,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: loading ? null : onSend,
                tooltip: context.l10n.send,
                style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                icon: const Icon(LucideIcons.arrowUp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
