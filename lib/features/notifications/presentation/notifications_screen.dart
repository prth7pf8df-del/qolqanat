import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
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
          if (items.isEmpty) return EmptyView(icon: Icons.notifications_none_outlined, title: context.l10n.notificationsEmpty, subtitle: context.l10n.notificationsEmptySubtitle);
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(notificationsProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final n = items[i];
                return Card(
                  color: n.isRead ? Colors.white : AppColors.softGreen,
                  child: ListTile(
                    leading: Icon(_icon(n.type), color: AppColors.primary),
                    title: Text(n.title, style: TextStyle(fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700)),
                    subtitle: Text(n.body),
                    trailing: n.isRead ? null : const Icon(Icons.circle, size: 10, color: AppColors.primary),
                    onTap: () async {
                      if (!n.isRead) {
                        await ref.read(notificationsRepositoryProvider).markRead(n.id);
                        ref.invalidate(notificationsProvider);
                      }
                    },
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
    'new_order' => Icons.assignment_add,
    'order_accepted' => Icons.check_circle_outline,
    'order_cancelled' => Icons.cancel_outlined,
    'order_completed' => Icons.task_alt,
    'order_in_progress' => Icons.handyman_outlined,
    'new_message' => Icons.chat_bubble_outline,
    _ => Icons.notifications_outlined,
  };
}
