import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../ds/components.dart';
import '../../../ds/marketplace.dart';
import '../../../ds/tokens.dart';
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
        data: (o) {
          const c = QColors.light;
          final l10n = context.l10n;
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(orderDetailProvider(orderId)),
            child: ListView(
              padding: EdgeInsets.fromLTRB(QSpace.page, 8, QSpace.page, 32 + MediaQuery.paddingOf(context).bottom),
              children: [
                QCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          QPhoto(source: photoForTexts([o.serviceName]), width: 60, height: 60, radius: QRadius.sm + 2),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(o.serviceName.isNotEmpty ? o.serviceName : l10n.service, style: QType.titleM),
                                const SizedBox(height: 6),
                                StatusChip(status: o.status),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (o.status != 'cancelled') ...[
                        const SizedBox(height: 18),
                        _Progress(status: o.status),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                QCard(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: Column(
                    children: [
                      _InfoRow(icon: LucideIcons.userRound, label: isProvider ? l10n.roleCustomer : l10n.roleProvider, value: (isProvider ? o.customerName : o.providerName).isNotEmpty ? (isProvider ? o.customerName : o.providerName) : '—'),
                      _InfoRow(icon: LucideIcons.mapPin, label: l10n.address, value: o.addressText.isNotEmpty ? o.addressText : l10n.notSpecifiedM),
                      if (o.addressLat != null && o.addressLng != null)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 30, bottom: 8),
                            child: TextButton.icon(
                              icon: const Icon(LucideIcons.map, size: 18),
                              label: Text(l10n.openInMap),
                              onPressed: () => launchUrl(
                                Uri.parse('https://2gis.kz/geo/${o.addressLng},${o.addressLat}'),
                                mode: LaunchMode.externalApplication,
                              ),
                            ),
                          ),
                        ),
                      _InfoRow(icon: LucideIcons.calendar, label: l10n.date, value: o.scheduledDate != null ? formatDate(o.scheduledDate) : l10n.notSpecifiedF),
                      _InfoRow(icon: LucideIcons.banknote, label: l10n.price, value: o.price > 0 ? formatPrice(o.price) : l10n.priceByAgreement),
                      if (o.description.isNotEmpty) _InfoRow(icon: LucideIcons.notebookText, label: l10n.comment, value: o.description),
                      if (o.cancelReason != null && o.cancelReason!.isNotEmpty) _InfoRow(icon: LucideIcons.info, label: l10n.cancelReason, value: o.cancelReason!),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(LucideIcons.messageCircle, size: 19),
                        label: Text(l10n.writeMessage),
                        onPressed: () async {
                          try {
                            final convs = await ref.read(chatRepositoryProvider).getConversations();
                            final conv = convs.where((c) => c.orderId == o.id).toList();
                            if (conv.isNotEmpty && context.mounted) {
                              context.push('/chat/${conv.first.id}?title=${Uri.encodeComponent(isProvider ? o.customerName : o.providerName)}');
                            } else if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.chatUnavailable)));
                            }
                          } catch (e) {
                            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
                          }
                        },
                      ),
                    ),
                    if (!isProvider && o.status != 'cancelled') ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(LucideIcons.wallet, size: 19),
                          label: Text(l10n.payment),
                          onPressed: () => context.push('/payment/${o.id}'),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                _Actions(order: o, isProvider: isProvider),
                const SizedBox(height: 24),
                Text(l10n.statusHistory, style: QType.titleM),
                const SizedBox(height: 10),
                if (o.statusHistory.isEmpty)
                  Text(l10n.statusHistoryEmpty, style: QType.body.copyWith(color: c.inkMuted))
                else
                  QCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        for (var i = 0; i < o.statusHistory.length; i++)
                          _HistoryRow(entry: o.statusHistory[i], last: i == o.statusHistory.length - 1),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.status});
  final String status;
  static const _steps = ['pending', 'accepted', 'in_progress', 'completed'];
  @override
  Widget build(BuildContext context) {
    const c = QColors.light;
    final l10n = context.l10n;
    final current = _steps.indexOf(status).clamp(0, 3);
    final labels = [l10n.filterPending, l10n.filterAccepted, l10n.filterInProgress, l10n.filterCompleted];
    return Semantics(
      label: statusLabel(l10n, status),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i <= current ? c.brand : c.surface100,
                  ),
                  child: i < current
                      ? const Icon(LucideIcons.check, size: 14, color: Colors.white)
                      : i == current
                      ? const Icon(Icons.circle, size: 8, color: Colors.white)
                      : null,
                ),
                if (i < 3)
                  Expanded(child: Container(height: 3, color: i < current ? c.brand : c.surface100)),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (var i = 0; i < 4; i++)
                Expanded(
                  // One line each; a long word shrinks instead of breaking.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: i == 0 ? Alignment.centerLeft : i == 3 ? Alignment.centerRight : Alignment.center,
                    child: Text(
                      labels[i],
                      maxLines: 1,
                      style: QType.caption.copyWith(
                        fontSize: 11,
                        color: i <= current ? c.ink : c.inkSubtle,
                        fontWeight: i == current ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.entry, required this.last});
  final Map<String, dynamic> entry;
  final bool last;
  @override
  Widget build(BuildContext context) {
    const c = QColors.light;
    final note = entry['note']?.toString() ?? '';
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 4),
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle),
              ),
              if (!last) Expanded(child: Container(width: 2, color: c.line)),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(statusLabel(context.l10n, entry['status']?.toString() ?? ''), style: QType.label),
                  if (note.isNotEmpty) Text(note, style: QType.body.copyWith(color: c.inkMuted)),
                  Text(formatDate(entry['created_at']?.toString()), style: QType.caption.copyWith(color: c.inkSubtle)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    const c = QColors.light;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: c.brand),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: QType.caption.copyWith(color: c.inkMuted)),
                const SizedBox(height: 1),
                Text(value, style: QType.body.copyWith(color: c.ink, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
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
        buttons.add(FilledButton(onPressed: () => _do(context, ref, 'accepted'), child: Text(context.l10n.acceptOrder)));
        buttons.add(const SizedBox(height: 8));
        buttons.add(OutlinedButton(onPressed: () => _cancel(context, ref), child: Text(context.l10n.decline)));
      } else if (o.status == 'accepted') {
        buttons.add(FilledButton(onPressed: () => _do(context, ref, 'in_progress'), child: Text(context.l10n.startWork)));
        buttons.add(const SizedBox(height: 8));
        buttons.add(OutlinedButton(onPressed: () => _cancel(context, ref), child: Text(context.l10n.cancelAction)));
      } else if (o.status == 'in_progress') {
        buttons.add(FilledButton(onPressed: () => _do(context, ref, 'completed'), child: Text(context.l10n.completeOrder)));
      }
    } else {
      if (o.status == 'pending' || o.status == 'accepted') {
        buttons.add(OutlinedButton(onPressed: () => _cancel(context, ref), child: Text(context.l10n.cancelOrder)));
      }
      if (o.status == 'completed' && !o.hasReview) {
        buttons.add(const SizedBox(height: 8));
        buttons.add(FilledButton(onPressed: () => context.push('/review/${o.id}?providerId=${o.providerId}').then((_) => ref.invalidate(orderDetailProvider(o.id))), child: Text(context.l10n.leaveReview)));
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
        scrollable: true,
        title: Text(context.l10n.cancelOrderConfirm),
        content: TextField(controller: ctrl, decoration: InputDecoration(labelText: context.l10n.reasonOptional)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.back)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.cancelAction)),
        ],
      ),
    );
    if (ok == true) await _do(context, ref, 'cancelled', note: ctrl.text.trim());
  }
}
