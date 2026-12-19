import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../ds/components.dart';
import '../../../ds/tokens.dart';
import '../../../core/widgets/common_widgets.dart';
import '../data/chat_repository.dart';
import '../../../l10n/l10n.dart';

class ConversationsScreen extends ConsumerWidget {
  const ConversationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(conversationsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.messages)),
      body: async.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: friendlyApiError(e), onRetry: () => ref.invalidate(conversationsProvider)),
        data: (items) {
          if (items.isEmpty) return EmptyView(icon: LucideIcons.messageCircle, title: context.l10n.conversationsEmpty, subtitle: context.l10n.guestChatsMessage);
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(conversationsProvider),
            child: ListView.separated(
              padding: EdgeInsets.fromLTRB(QSpace.page, 8, QSpace.page, 24 + MediaQuery.paddingOf(context).bottom),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                const q = QColors.light;
                final c = items[i];
                final unread = c.unreadCount > 0;
                return QCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => context.push('/chat/${c.id}?title=${Uri.encodeComponent(c.otherName)}').then((_) => ref.invalidate(conversationsProvider)),
                  child: Row(
                    children: [
                      QAvatar(name: c.otherName, size: 50),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.otherName, maxLines: 1, overflow: TextOverflow.ellipsis, style: QType.titleS.copyWith(fontSize: 15)),
                            const SizedBox(height: 3),
                            Text(
                              c.lastMessage ?? context.l10n.orderNumber(c.orderId),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: QType.body.copyWith(color: unread ? q.ink : q.inkMuted, fontWeight: unread ? FontWeight.w600 : FontWeight.w400),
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
                          decoration: BoxDecoration(color: q.brand, borderRadius: BorderRadius.circular(QRadius.pill)),
                          child: Text('${c.unreadCount}', style: QType.caption.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                        )
                      else
                        Icon(LucideIcons.chevronRight, color: q.inkSubtle),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
