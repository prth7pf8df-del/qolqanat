import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../auth/data/auth_controller.dart';
import '../../chat/data/chat_repository.dart';
import '../data/orders_repository.dart';
import '../../../l10n/l10n.dart';

class OrderDetailScreen extends ConsumerWidget {
  final int orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(orderDetailProvider(orderId));
    final user = ref.watch(authControllerProvider).user;
    final isProvider = user?.activeRole == 'provider';

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.orderNumber(orderId))),
      body: async.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: friendlyApiError(e), onRetry: () => ref.invalidate(orderDetailProvider(orderId))),
        data: (o) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(orderDetailProvider(orderId)),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(children: [
                Expanded(child: Text(o.serviceName.isNotEmpty ? o.serviceName : context.l10n.service, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800))),
                StatusChip(status: o.status),
              ]),
              const SizedBox(height: 16),
              _InfoRow(label: context.l10n.roleProvider, value: o.providerName.isNotEmpty ? o.providerName : '—'),
              _InfoRow(label: context.l10n.roleCustomer, value: o.customerName.isNotEmpty ? o.customerName : '—'),
              _InfoRow(label: context.l10n.address, value: o.addressText.isNotEmpty ? o.addressText : context.l10n.notSpecifiedM),
              _InfoRow(label: context.l10n.date, value: o.scheduledDate != null ? formatDate(o.scheduledDate) : context.l10n.notSpecifiedF),
              _InfoRow(label: context.l10n.price, value: o.price > 0 ? formatPrice(o.price) : context.l10n.priceByAgreement),
              if (o.description.isNotEmpty) _InfoRow(label: context.l10n.comment, value: o.description),
              if (o.cancelReason != null && o.cancelReason!.isNotEmpty) _InfoRow(label: context.l10n.cancelReason, value: o.cancelReason!),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(child: OutlinedButton.icon(
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: Text(context.l10n.writeMessage),
                  onPressed: () async {
                    try {
                      final convs = await ref.read(chatRepositoryProvider).getConversations();
                      final conv = convs.where((c) => c.orderId == o.id).toList();
                      if (conv.isNotEmpty && context.mounted) {
                        context.push('/chat/${conv.first.id}?title=${Uri.encodeComponent(isProvider ? o.customerName : o.providerName)}');
                      } else if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.chatUnavailable)));
                      }
                    } catch (e) {
                      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
                    }
                  },
                )),
                const SizedBox(width: 10),
                if (!isProvider && o.status != 'cancelled')
                  Expanded(child: OutlinedButton.icon(
                    icon: const Icon(Icons.payment_outlined),
                    label: Text(context.l10n.payment),
                    onPressed: () => context.push('/payment/${o.id}'),
                  )),
              ]),
              const SizedBox(height: 20),
              Text(context.l10n.statusHistory, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (o.statusHistory.isEmpty)
                Text(context.l10n.statusHistoryEmpty, style: const TextStyle(color: AppColors.muted))
              else
                ...o.statusHistory.map((h) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.circle, size: 10, color: AppColors.primary),
                      title: Text(statusLabel(context.l10n, h['status']?.toString() ?? '')),
                      subtitle: (h['note'] != null && h['note'].toString().isNotEmpty) ? Text(h['note'].toString()) : null,
                      trailing: Text(formatDate(h['created_at']?.toString()), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                    )),
              const SizedBox(height: 20),
              _Actions(order: o, isProvider: isProvider),
            ],
          ),
        ),
      ),
    );
  }


}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 110, child: Text(label, style: const TextStyle(color: AppColors.muted))),
        Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
      ]),
    );
  }
}

class _Actions extends ConsumerWidget {
  final OrderModel order;
  final bool isProvider;
  const _Actions({required this.order, required this.isProvider});

  Future<void> _do(BuildContext context, WidgetRef ref, String status, {String? note}) async {
    try {
      await ref.read(ordersRepositoryProvider).updateStatus(order.id, status, note: note);
      ref.invalidate(orderDetailProvider(order.id));
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.orderStatusUpdated)));
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = order;
    final buttons = <Widget>[];
    if (isProvider) {
      if (o.status == 'pending') {
        buttons.add(ElevatedButton(onPressed: () => _do(context, ref, 'accepted'), child: Text(context.l10n.acceptOrder)));
        buttons.add(const SizedBox(height: 8));
        buttons.add(OutlinedButton(onPressed: () => _cancel(context, ref), child: Text(context.l10n.decline)));
      } else if (o.status == 'accepted') {
        buttons.add(ElevatedButton(onPressed: () => _do(context, ref, 'in_progress'), child: Text(context.l10n.startWork)));
        buttons.add(const SizedBox(height: 8));
        buttons.add(OutlinedButton(onPressed: () => _cancel(context, ref), child: Text(context.l10n.cancelAction)));
      } else if (o.status == 'in_progress') {
        buttons.add(ElevatedButton(onPressed: () => _do(context, ref, 'completed'), child: Text(context.l10n.completeOrder)));
      }
    } else {
      if (o.status == 'pending' || o.status == 'accepted') {
        buttons.add(OutlinedButton(onPressed: () => _cancel(context, ref), child: Text(context.l10n.cancelOrder)));
      }
      if (o.status == 'completed' && !o.hasReview) {
        buttons.add(const SizedBox(height: 8));
        buttons.add(ElevatedButton(onPressed: () => context.push('/review/${o.id}?providerId=${o.providerId}').then((_) => ref.invalidate(orderDetailProvider(o.id))), child: Text(context.l10n.leaveReview)));
      }
    }
    if (buttons.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: buttons);
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.cancelOrderConfirm),
        content: TextField(controller: ctrl, decoration: InputDecoration(labelText: context.l10n.reasonOptional)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.back)),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.cancelAction)),
        ],
      ),
    );
    if (ok == true) await _do(context, ref, 'cancelled', note: ctrl.text.trim());
  }
}
