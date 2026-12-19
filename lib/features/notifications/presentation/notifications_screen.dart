import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../ds/components.dart';
import '../../../ds/tokens.dart';
import '../../../core/widgets/common_widgets.dart';
import '../data/notifications_repository.dart';
import '../../../l10n/l10n.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(notificationsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.notifications),
        actions: [
          TextButton(onPressed: () async {
            await ref.read(notificationsRepositoryProvider).markAllRead();
            ref.invalidate(notificationsProvider);
          }, child: Text(context.l10n.markAllRead))
        ],
      ),
      body: async.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: friendlyApiError(e), onRetry: () => ref.invalidate(notificationsProvider)),
        data: (items) {
          if (items.isEmpty) return EmptyView(icon: LucideIcons.bell, title: context.l10n.notificationsEmpty, subtitle: context.l10n.notificationsEmptySubtitle);
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(notificationsProvider),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(QSpace.page, 8, QSpace.page, 24),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final n = items[i];
                const q = QColors.light;
                return QCard(
                  color: n.isRead ? q.surface0 : q.brandTint,
                  shadow: n.isRead,
                  border: n.isRead,
                  padding: const EdgeInsets.all(14),
                  onTap: () async {
                    if (!n.isRead) {
                      await ref.read(notificationsRepositoryProvider).markRead(n.id);
                      ref.invalidate(notificationsProvider);
                    }
                  },
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: n.isRead ? q.surface100 : q.surface0, shape: BoxShape.circle),
                        child: Icon(_icon(n.type), color: q.brand, size: 21),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(n.title, style: QType.titleS.copyWith(fontSize: 15, fontWeight: n.isRead ? FontWeight.w600 : FontWeight.w700)),
                            if (n.body.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(n.body, style: QType.body.copyWith(color: q.inkMuted)),
                            ],
                          ],
                        ),
                      ),
                      if (!n.isRead)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 8),
                          child: Icon(Icons.circle, size: 9, color: q.brand),
                        ),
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

  IconData _icon(String type) => switch (type) {
    'new_order' => LucideIcons.clipboardPlus,
    'order_accepted' => LucideIcons.circleCheck,
    'order_cancelled' => LucideIcons.circleX,
    'order_completed' => LucideIcons.circleCheck,
    'order_in_progress' => LucideIcons.wrench,
    'new_message' => LucideIcons.messageCircle,
    _ => LucideIcons.bell,
  };
}
