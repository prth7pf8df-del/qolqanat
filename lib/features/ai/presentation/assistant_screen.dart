import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../data/ai_repository.dart';
import '../../../l10n/l10n.dart';

class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});
  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final List<Map<String, dynamic>> _messages = []; // {role, content, analysis, providers}
  bool _loading = false;
  int? _conversationId;

  @override
  void dispose() { _ctrl.dispose(); _scroll.dispose(); super.dispose(); }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _loading) return;
    _ctrl.clear();
    setState(() {
      _messages.add({'role': 'user', 'content': text});
      _loading = true;
    });
    _scrollDown();
    try {
      final res = await ref.read(aiRepositoryProvider).quickAsk(text: text, language: 'ru', conversationId: _conversationId);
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
        _messages.add({'role': 'assistant', 'content': context.l10n.errorPrefixed(friendlyApiError(e)), 'isError': true});
      });
    } finally {
      if (mounted) setState(() => _loading = false);
      _scrollDown();
    }
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent + 120, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.aiAssistant),
        actions: [IconButton(onPressed: () => context.push('/vision'), icon: const Icon(LucideIcons.camera), tooltip: context.l10n.photoAnalysis)],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_loading ? 1 : 0),
              itemBuilder: (context, i) {
                if (i >= _messages.length) return const Align(alignment: Alignment.centerLeft, child: Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator()));
                final m = _messages[i];
                final isUser = m['role'] == 'user';
                final analysis = (m['analysis'] as Map?)?.cast<String, dynamic>();
                final providers = (m['providers'] as List? ?? []);
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.86),
                    decoration: BoxDecoration(
                      color: isUser ? AppColors.forest : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: isUser ? null : Border.all(color: AppColors.border),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(m['content']?.toString() ?? '', style: TextStyle(color: isUser ? Colors.white : AppColors.text, height: 1.4)),
                      if (analysis != null) ...[
                        const SizedBox(height: 10),
                        if ((analysis['urgency'] ?? '') == 'emergency')
                          Container(padding: const EdgeInsets.all(8), margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: AppColors.danger.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)), child: Text(context.l10n.emergencyWarning, style: const TextStyle(color: AppColors.danger, fontSize: 12))),
                        if ((analysis['category_name'] ?? '').toString().isNotEmpty)
                          Text(context.l10n.categoryLabel('${analysis['category_name']}'), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        if ((analysis['category_slug'] ?? '').toString().isNotEmpty)
                          TextButton.icon(
                            onPressed: () => context.push(
                              '/category/${analysis['category_slug']}?name=${Uri.encodeComponent(analysis['category_name']?.toString() ?? '')}',
                            ),
                            icon: const Icon(LucideIcons.search),
                            label: Text(context.l10n.findServiceInCategory),
                          ),
                        if ((analysis['required_skills'] as List?)?.isNotEmpty == true)
                          Text(context.l10n.skillsLabel((analysis['required_skills'] as List).join(', ')), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                        if ((analysis['safe_actions'] as List?)?.isNotEmpty == true) ...[
                          const SizedBox(height: 6),
                          Text(context.l10n.safeActions, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                          ...((analysis['safe_actions'] as List).map((e) => Text('• $e', style: const TextStyle(fontSize: 12, color: AppColors.muted)))),
                        ],
                        if ((analysis['disclaimer'] ?? '').toString().isNotEmpty)
                          Padding(padding: const EdgeInsets.only(top: 8), child: Text(analysis['disclaimer'].toString(), style: const TextStyle(fontSize: 11, color: AppColors.muted))),
                      ],
                      if (providers.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(context.l10n.matchingProsColon, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                        const SizedBox(height: 6),
                        ...providers.take(3).map((p) {
                          final m = (p as Map).cast<String, dynamic>();
                          return Card(margin: const EdgeInsets.only(bottom: 6), child: ListTile(
                            dense: true,
                            title: Text(m['display_name'] ?? context.l10n.roleProvider),
                            subtitle: Text('⭐ ${m['rating_avg'] ?? 0} • ${m['city'] ?? ''}'),
                            trailing: const Icon(LucideIcons.chevronRight),
                            onTap: () => context.push('/provider/${m['id']}'),
                          ));
                        }),
                      ]
                    ]),
                  ),
                );
              },
            ),
          ),
          SafeArea(top: false, child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(children: [
              Expanded(child: TextField(controller: _ctrl, decoration: InputDecoration(hintText: context.l10n.describeProblemHint), minLines: 1, maxLines: 4)),
              const SizedBox(width: 8),
              IconButton.filled(onPressed: _loading ? null : _send, icon: const Icon(LucideIcons.send)),
            ]),
          )),
        ],
      ),
    );
  }
}
