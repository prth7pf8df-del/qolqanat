import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../ds/components.dart';
import '../../../ds/tokens.dart';
import '../../../core/widgets/common_widgets.dart';
import '../data/chat_repository.dart';
import '../../ai/data/ai_repository.dart';
import '../../../l10n/l10n.dart';

class ConversationsScreen extends ConsumerWidget {
  const ConversationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(conversationsProvider);
    final aiAsync = ref.watch(aiConversationsProvider);
    Future<void> refresh() async {
      ref.invalidate(conversationsProvider);
      ref.invalidate(aiConversationsProvider);
    }

    final ai = aiAsync.valueOrNull ?? const <Map<String, dynamic>>[];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.messages)),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: QSectionHeader(
                title: l10n.aiChatsTitle,
                padding: const EdgeInsets.fromLTRB(
                  QSpace.page,
                  8,
                  QSpace.page,
                  12,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: QSpace.page),
              sliver: SliverToBoxAdapter(
                child: _AiEntry(hasHistory: ai.isNotEmpty),
              ),
            ),
            if (ai.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  QSpace.page,
                  10,
                  QSpace.page,
                  0,
                ),
                sliver: SliverList.separated(
                  itemCount: ai.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => _AiConversationTile(data: ai[i]),
                ),
              ),
            SliverToBoxAdapter(
              child: QSectionHeader(title: l10n.proChatsTitle),
            ),
            ...async.when(
              loading: () => [
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
              ],
              error: (e, _) => [
                SliverToBoxAdapter(
                  child: ErrorView(
                    message: friendlyApiError(e),
                    onRetry: () => ref.invalidate(conversationsProvider),
                  ),
                ),
              ],
              data: (items) => items.isEmpty
                  ? [
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: QSpace.page,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: QMessage(
                            compact: true,
                            icon: LucideIcons.messageCircle,
                            title: l10n.conversationsEmpty,
                            message: l10n.guestChatsMessage,
                          ),
                        ),
                      ),
                    ]
                  : [
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: QSpace.page,
                        ),
                        sliver: SliverList.separated(
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, i) =>
                              _ProChatTile(c: items[i]),
                        ),
                      ),
                    ],
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 24 + MediaQuery.paddingOf(context).bottom,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProChatTile extends ConsumerWidget {
  const _ProChatTile({required this.c});
  final ConversationModel c;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const q = QColors.light;
    final unread = c.unreadCount > 0;
    return QCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context
          .push('/chat/${c.id}?title=${Uri.encodeComponent(c.otherName)}')
          .then((_) => ref.invalidate(conversationsProvider)),
      child: Row(
        children: [
          QAvatar(name: c.otherName, size: 50),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.otherName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: QType.titleS.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 3),
                Text(
                  c.lastMessage ?? context.l10n.orderNumber(c.orderId),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: QType.body.copyWith(
                    color: unread ? q.ink : q.inkMuted,
                    fontWeight: unread ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (unread)
            Container(
              constraints: const BoxConstraints(minWidth: 22),
              height: 22,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: q.brand,
                borderRadius: BorderRadius.circular(QRadius.pill),
              ),
              child: Text(
                '${c.unreadCount}',
                style: QType.caption.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            Icon(LucideIcons.chevronRight, color: q.inkSubtle),
        ],
      ),
    );
  }
}

/// "Ask" and "By photo" shortcuts above the AI history.
class _AiEntry extends StatelessWidget {
  const _AiEntry({required this.hasHistory});
  final bool hasHistory;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = QColors.light;
    Widget button(IconData icon, String label, String route) => Expanded(
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          backgroundColor: c.surface0,
        ),
        onPressed: () => context.push(route),
        icon: Icon(icon, size: 18),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!hasHistory) ...[
          Text(
            l10n.aiHistoryEmpty,
            style: QType.body.copyWith(color: c.inkMuted),
          ),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            button(LucideIcons.sparkles, l10n.aiAskNew, '/assistant'),
            const SizedBox(width: 10),
            button(LucideIcons.camera, l10n.aiPhotoNew, '/vision'),
          ],
        ),
      ],
    );
  }
}

class _AiConversationTile extends ConsumerWidget {
  const _AiConversationTile({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = QColors.light;
    final l10n = context.l10n;
    final last = (data['last_message'] as Map?)?.cast<String, dynamic>();
    final structured = (last?['structured_data'] as Map?)
        ?.cast<String, dynamic>();
    final isPhoto =
        structured?.containsKey('detected_object') == true ||
        structured?['type'] == 'price_estimate';
    final title = '${data['title'] ?? ''}'.trim().isEmpty
        ? l10n.aiAssistant
        : '${data['title']}';
    var preview = '${last?['content'] ?? ''}';
    if (preview == '[Фото проблемы]') preview = l10n.photoMessage;
    final date = '${data['updated_at'] ?? ''}';
    return QCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context
          .push('/assistant?id=${data['id']}')
          .then((_) => ref.invalidate(aiConversationsProvider)),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: c.forest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              isPhoto ? LucideIcons.camera : LucideIcons.sparkles,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: QType.titleS.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 3),
                Text(
                  preview,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: QType.body.copyWith(color: c.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (date.isNotEmpty)
            Text(
              formatDate(date),
              style: QType.caption.copyWith(color: c.inkSubtle),
            )
          else
            Icon(LucideIcons.chevronRight, color: c.inkSubtle),
        ],
      ),
    );
  }
}
