import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../auth/data/auth_controller.dart';
import '../../orders/data/orders_repository.dart';
import '../../../l10n/l10n.dart';

class ProviderDashboardScreen extends ConsumerWidget {
  const ProviderDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final allAsync = ref.watch(myOrdersProvider('provider:all'));
    final pendingAsync = ref.watch(myOrdersProvider('provider:pending'));
    final name = (user?.firstName.trim().isNotEmpty == true) ? user!.firstName.trim() : context.l10n.helloFallback;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.navWorkspace),
        actions: [
          IconButton(
            tooltip: context.l10n.notifications,
            onPressed: () => context.push('/notifications'),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(myOrdersProvider('provider:all'));
          ref.invalidate(myOrdersProvider('provider:pending'));
          await ref.read(authControllerProvider.notifier).refreshMe();
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Text(context.l10n.helloName(name), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
            const SizedBox(height: 6),
            Text(context.l10n.dashboardSubtitle, style: const TextStyle(color: AppColors.muted, fontSize: 14)),
            const SizedBox(height: 20),

            _StatusCard(
              isAvailable: user?.providerProfile?.isAvailable ?? true,
              onManage: () => context.push('/edit-provider-profile'),
            ),
            const SizedBox(height: 16),

            allAsync.when(
              loading: () => const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: LoadingView()),
              error: (e, _) => _InlineError(message: friendlyApiError(e), onRetry: () => ref.invalidate(myOrdersProvider('provider:all'))),
              data: (orders) {
                final pending = orders.where((o) => o.status == 'pending').length;
                final active = orders.where((o) => o.status == 'accepted' || o.status == 'in_progress').length;
                final completed = orders.where((o) => o.status == 'completed').length;
                return Row(
                  children: [
                    Expanded(child: _MetricTile(label: context.l10n.dashboardNew, value: '$pending', emphasis: pending > 0)),
                    const SizedBox(width: 10),
                    Expanded(child: _MetricTile(label: context.l10n.dashboardActive, value: '$active')),
                    const SizedBox(width: 10),
                    Expanded(child: _MetricTile(label: context.l10n.dashboardCompleted, value: '$completed')),
                  ],
                );
              },
            ),

            const SizedBox(height: 24),
            _ProfileHint(onTap: () => context.push('/edit-provider-profile')),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(child: Text(context.l10n.dashboardNewRequests, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                TextButton(onPressed: () => context.push('/orders'), child: Text(context.l10n.allOrders)),
              ],
            ),
            const SizedBox(height: 4),

            pendingAsync.when(
              loading: () => const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: LoadingView()),
              error: (e, _) => _InlineError(message: friendlyApiError(e), onRetry: () => ref.invalidate(myOrdersProvider('provider:pending'))),
              data: (orders) {
                if (orders.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                    child: Text(context.l10n.dashboardNoRequests, style: const TextStyle(color: AppColors.muted, height: 1.45)),
                  );
                }
                return Column(
                  children: orders.take(5).map((order) => _RequestCard(
                    order: order,
                    onOpen: () => context.push('/order/${order.id}').then((_) {
                      ref.invalidate(myOrdersProvider('provider:all'));
                      ref.invalidate(myOrdersProvider('provider:pending'));
                    }),
                    onAccept: () => _updateStatus(context, ref, order.id, 'accepted'),
                    onDecline: () => _confirmDecline(context, ref, order.id),
                  )).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatus(BuildContext context, WidgetRef ref, int orderId, String status, {String? note}) async {
    try {
      await ref.read(ordersRepositoryProvider).updateStatus(orderId, status, note: note);
      ref.invalidate(myOrdersProvider('provider:all'));
      ref.invalidate(myOrdersProvider('provider:pending'));
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
      }
    }
  }

  Future<void> _confirmDecline(BuildContext context, WidgetRef ref, int orderId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.declineRequestConfirm),
        content: Text(context.l10n.declineRequestHint),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.back)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.decline)),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await _updateStatus(context, ref, orderId, 'cancelled', note: context.l10n.declinedByProvider);
    }
  }
}

class _StatusCard extends StatelessWidget {
  final bool isAvailable;
  final VoidCallback onManage;
  const _StatusCard({required this.isAvailable, required this.onManage});

  @override
  Widget build(BuildContext context) {
    final color = isAvailable ? AppColors.success : AppColors.accent;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Row(
        children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(isAvailable ? context.l10n.dashboardAccepting : context.l10n.dashboardNotAccepting, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 2),
              Text(isAvailable ? context.l10n.dashboardAcceptingHint : context.l10n.dashboardNotAcceptingHint, style: const TextStyle(color: AppColors.muted, fontSize: 13, height: 1.35)),
            ]),
          ),
          const SizedBox(width: 8),
          TextButton(onPressed: onManage, child: Text(context.l10n.configure)),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasis;
  const _MetricTile({required this.label, required this.value, this.emphasis = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: emphasis ? AppColors.primary : AppColors.text)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
      ]),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onOpen;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  const _RequestCard({required this.order, required this.onOpen, required this.onAccept, required this.onDecline});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        InkWell(
          onTap: onOpen,
          child: Row(
            children: [
              Expanded(child: Text(order.serviceName.isNotEmpty ? order.serviceName : context.l10n.orderNumber(order.id), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
              Text(formatPrice(order.price), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: AppColors.muted, size: 20),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(order.customerName, style: const TextStyle(color: AppColors.inkSoft, fontSize: 13)),
        if (order.addressText.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(order.addressText, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
        ],
        if (order.description.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(order.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.inkSoft)),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: ElevatedButton(onPressed: onAccept, child: Text(context.l10n.accept))),
            const SizedBox(width: 10),
            Expanded(child: OutlinedButton(onPressed: onDecline, child: Text(context.l10n.decline))),
          ],
        ),
      ]),
    );
  }
}

class _ProfileHint extends StatelessWidget {
  final VoidCallback onTap;
  const _ProfileHint({required this.onTap});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            const Icon(Icons.person_outline_rounded, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.l10n.profileAndServices, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(context.l10n.profileAndServicesHint, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              ]),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _InlineError({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(children: [
        Expanded(child: Text(message, style: const TextStyle(color: AppColors.muted))),
        TextButton(onPressed: onRetry, child: Text(context.l10n.retry)),
      ]),
    );
  }
}
