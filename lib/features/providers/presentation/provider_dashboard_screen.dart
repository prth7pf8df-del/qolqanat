import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import 'package:flutter/services.dart';

import '../../../ds/components.dart';
import '../../../ds/marketplace.dart';
import '../../../ds/tokens.dart';
import '../../home/presentation/app_shell.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../auth/data/auth_controller.dart';
import '../../orders/data/orders_repository.dart';
import '../../../l10n/l10n.dart';

const _c = QColors.light;

class ProviderDashboardScreen extends ConsumerWidget {
  const ProviderDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final allAsync = ref.watch(myOrdersProvider('provider:all'));
    final pendingAsync = ref.watch(myOrdersProvider('provider:pending'));
    final name = (user?.firstName.trim().isNotEmpty == true) ? user!.firstName.trim() : context.l10n.helloFallback;

    final isAvailable = user?.providerProfile?.isAvailable ?? true;
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _c.surface50,
        body: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(myOrdersProvider('provider:all'));
            ref.invalidate(myOrdersProvider('provider:pending'));
            await ref.read(authControllerProvider.notifier).refreshMe();
          },
          child: ListView(
            padding: EdgeInsets.only(bottom: 28 + MediaQuery.paddingOf(context).bottom),
            children: [
              Container(
                padding: EdgeInsets.fromLTRB(QSpace.page, top + 12, QSpace.page, 22),
                decoration: BoxDecoration(
                  color: _c.forest,
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(QRadius.xl)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        QBadge(
                          label: context.l10n.navWorkspace,
                          kind: QBadgeKind.neutral,
                          icon: LucideIcons.layoutDashboard,
                          onDark: true,
                        ),
                        const Spacer(),
                        QGlassButton(
                          dark: true,
                          icon: LucideIcons.bell,
                          tooltip: context.l10n.notifications,
                          onPressed: () => context.push('/notifications'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(context.l10n.helloName(name), style: QType.display.copyWith(color: Colors.white)),
                    const SizedBox(height: 4),
                    Text(context.l10n.dashboardSubtitle, style: QType.body.copyWith(color: const Color(0xFFB9D9C7))),
                    const SizedBox(height: 18),
                    allAsync.when(
                      loading: () => const Row(
                        children: [
                          Expanded(child: QSkeleton(height: 72, radius: QRadius.md)),
                          SizedBox(width: 10),
                          Expanded(child: QSkeleton(height: 72, radius: QRadius.md)),
                          SizedBox(width: 10),
                          Expanded(child: QSkeleton(height: 72, radius: QRadius.md)),
                        ],
                      ),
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
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(QSpace.page, 18, QSpace.page, 0),
                child: Column(
                  children: [
                    _StatusCard(isAvailable: isAvailable, onManage: () => context.push('/edit-provider-profile')),
                    const SizedBox(height: 10),
                    _ProfileHint(onTap: () => context.push('/edit-provider-profile')),
                  ],
                ),
              ),
              QSectionHeader(
                title: context.l10n.dashboardNewRequests,
                action: context.l10n.allOrders,
                onAction: () => ref.read(shellTabProvider.notifier).state = 1,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: QSpace.page),
                child: pendingAsync.when(
                  loading: () => const Column(
                    children: [QSkeleton(height: 150, radius: QRadius.md), SizedBox(height: 10), QSkeleton(height: 150, radius: QRadius.md)],
                  ),
                  error: (e, _) => _InlineError(message: friendlyApiError(e), onRetry: () => ref.invalidate(myOrdersProvider('provider:pending'))),
                  data: (orders) {
                    if (orders.isEmpty) {
                      return QMessage(compact: true, icon: LucideIcons.inbox, title: context.l10n.dashboardNoRequests);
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
              ),
            ],
          ),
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
    final color = isAvailable ? _c.success : _c.warning;
    return QCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: isAvailable ? _c.brandTint : _c.warningTint, shape: BoxShape.circle),
            child: Icon(isAvailable ? LucideIcons.toggleRight : LucideIcons.toggleLeft, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(isAvailable ? context.l10n.dashboardAccepting : context.l10n.dashboardNotAccepting, style: QType.titleS.copyWith(fontSize: 15)),
              const SizedBox(height: 2),
              Text(isAvailable ? context.l10n.dashboardAcceptingHint : context.l10n.dashboardNotAcceptingHint, style: QType.caption.copyWith(color: _c.inkMuted, fontSize: 12.5)),
            ]),
          ),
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: emphasis ? _c.accent : const Color(0x14FFFFFF),
        borderRadius: BorderRadius.circular(QRadius.md),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: QType.display.copyWith(color: Colors.white, fontSize: 26)),
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: QType.caption.copyWith(color: emphasis ? Colors.white : const Color(0xFFB9D9C7))),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: QCard(
        onTap: onOpen,
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            children: [
              QPhoto(source: photoForTexts([order.serviceName]), width: 48, height: 48, radius: QRadius.sm),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(order.serviceName.isNotEmpty ? order.serviceName : context.l10n.orderNumber(order.id), style: QType.titleS.copyWith(fontSize: 15)),
                  Text(order.customerName, style: QType.caption.copyWith(color: _c.inkMuted, fontSize: 12.5)),
                ]),
              ),
              Text(formatPrice(order.price), style: QType.label.copyWith(color: _c.forest)),
            ],
          ),
          if (order.addressText.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(children: [
              Icon(LucideIcons.mapPin, size: 16, color: _c.inkSubtle),
              const SizedBox(width: 6),
              Expanded(child: Text(order.addressText, maxLines: 1, overflow: TextOverflow.ellipsis, style: QType.body.copyWith(color: _c.inkMuted))),
            ]),
          ],
          if (order.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(order.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: QType.body.copyWith(color: _c.ink)),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: FilledButton(onPressed: onAccept, child: Text(context.l10n.accept))),
              const SizedBox(width: 10),
              Expanded(child: OutlinedButton(onPressed: onDecline, child: Text(context.l10n.decline))),
            ],
          ),
        ]),
      ),
    );
  }
}

class _ProfileHint extends StatelessWidget {
  final VoidCallback onTap;
  const _ProfileHint({required this.onTap});
  @override
  Widget build(BuildContext context) {
    return QCard(
      onTap: onTap,
      color: _c.brandTint,
      shadow: false,
      border: false,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(LucideIcons.store, color: _c.forest),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.l10n.profileAndServices, style: QType.titleS.copyWith(fontSize: 15)),
              const SizedBox(height: 2),
              Text(context.l10n.profileAndServicesHint, style: QType.caption.copyWith(color: _c.inkMuted, fontSize: 12.5)),
            ]),
          ),
          Icon(LucideIcons.chevronRight, color: _c.forest),
        ],
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _InlineError({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) => InlineRetry(message: message, onRetry: onRetry);
}
