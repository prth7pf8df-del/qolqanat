import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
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
          if (items.isEmpty) return EmptyView(icon: Icons.chat_bubble_outline, title: context.l10n.conversationsEmpty, subtitle: context.l10n.guestChatsMessage);
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(conversationsProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final c = items[i];
                return ListTile(
                  leading: CircleAvatar(backgroundColor: AppColors.softGreen, child: Text(c.otherName.isNotEmpty ? c.otherName[0].toUpperCase() : '?', style: const TextStyle(color: AppColors.primary))),
                  title: Text(c.otherName, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(c.lastMessage ?? context.l10n.orderNumber(c.orderId), maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: c.unreadCount > 0 ? CircleAvatar(radius: 11, backgroundColor: AppColors.primary, child: Text('${c.unreadCount}', style: const TextStyle(color: Colors.white, fontSize: 11))) : const Icon(Icons.chevron_right),
                  onTap: () => context.push('/chat/${c.id}?title=${Uri.encodeComponent(c.otherName)}').then((_) => ref.invalidate(conversationsProvider)),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
