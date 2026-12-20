import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/network/api_client.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../ds/components.dart';
import '../../../ds/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../orders/data/orders_repository.dart';
import '../data/payments_repository.dart';
import 'cards_screen.dart';

/// Payment for an order: directly to the specialist (cash or transfer), or
/// by a saved card in test mode. No real payment service is connected yet,
/// so the card option says so and nothing is charged.
class PaymentScreen extends ConsumerStatefulWidget {
  final int orderId;
  const PaymentScreen({super.key, required this.orderId});
  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  bool _loading = false;
  PaymentModel? _saved;
  String _method = 'cash';
  int? _cardId;

  Future<void> _confirm() async {
    final byCard = _method == 'card_test';
    if (byCard && _cardId == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.chooseCard)));
      return;
    }
    setState(() => _loading = true);
    try {
      final repo = ref.read(paymentsRepositoryProvider);
      var p = await repo.create(widget.orderId, _method, cardId: byCard ? _cardId : null);
      // Test card payments are confirmed straight away; the server marks
      // them as test payments with nothing charged.
      if (byCard) p = await repo.pay(p.id);
      setState(() => _saved = p);
      ref.invalidate(paymentsListProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.paymentMethodSaved)),
        );
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = QColors.light;
    final orderAsync = ref.watch(orderDetailProvider(widget.orderId));
    final paymentsAsync = ref.watch(paymentsListProvider);
    final existing =
        _saved ??
        paymentsAsync.valueOrNull
            ?.where((p) => p.orderId == widget.orderId)
            .firstOrNull;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.payment)),
      body: orderAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => QMessage(
          icon: LucideIcons.wifiOff,
          title: friendlyApiError(e),
          action: l10n.retry,
          onAction: () => ref.invalidate(orderDetailProvider(widget.orderId)),
        ),
        data: (order) => ListView(
          padding: const EdgeInsets.fromLTRB(QSpace.page, 16, QSpace.page, 24),
          children: [
            // Amount summary
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: c.forest,
                borderRadius: BorderRadius.circular(QRadius.lg),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.amountDue,
                    style: QType.body.copyWith(color: const Color(0xCCFFFFFF)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatPrice(order.price),
                    style: QType.display.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      QAvatar(
                        name: order.providerName,
                        url: order.providerAvatar,
                        size: 36,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.providerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: QType.titleS.copyWith(color: Colors.white),
                            ),
                            Text(
                              '${l10n.orderNumber(order.id)} · ${order.serviceName}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: QType.caption.copyWith(
                                color: const Color(0xCCFFFFFF),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(l10n.paymentMethod, style: QType.titleM),
            const SizedBox(height: 12),
            _MethodCard(
              icon: LucideIcons.handCoins,
              title: l10n.payDirect,
              subtitle: l10n.payDirectHint,
              selected: _method == 'cash',
              onTap: existing == null ? () => setState(() => _method = 'cash') : null,
            ),
            const SizedBox(height: 10),
            _MethodCard(
              icon: LucideIcons.creditCard,
              title: l10n.payByCardTest,
              subtitle: l10n.payByCardTestHint,
              selected: _method == 'card_test',
              onTap: existing == null ? () => setState(() => _method = 'card_test') : null,
            ),
            if (_method == 'card_test' && existing == null) ...[
              const SizedBox(height: 14),
              _CardPicker(
                selectedId: _cardId,
                onSelected: (id) => setState(() => _cardId = id),
              ),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.brandTint,
                borderRadius: BorderRadius.circular(QRadius.md),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(LucideIcons.shieldCheck, size: 20, color: c.forest),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _method == 'card_test' ? l10n.payByCardNotice : l10n.payDirectNotice,
                      style: QType.body.copyWith(color: c.forest),
                    ),
                  ),
                ],
              ),
            ),
            if (existing != null) ...[
              const SizedBox(height: 16),
              _StatusCard(payment: existing),
            ],
          ],
        ),
      ),
      bottomNavigationBar:
          orderAsync.hasValue &&
              existing == null &&
              orderAsync.value!.status != 'cancelled'
          ? QActionBar(
              child: FilledButton(
                onPressed: _loading ? null : _confirm,
                child: _loading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_method == 'card_test' ? l10n.payTest : l10n.payConfirmMethod),
              ),
            )
          : null,
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  // Once a payment exists the other method is shown dimmed.
  bool get enabled => onTap != null || selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = QColors.light;
    return Semantics(
      selected: selected,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: GestureDetector(
        onTap: enabled ? onTap : null,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.surface0,
            borderRadius: BorderRadius.circular(QRadius.md),
            border: Border.all(
              color: selected ? c.brand : c.line,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: selected ? c.brandTint : c.surface100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 22,
                  color: selected ? c.brand : c.inkMuted,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: QType.titleS),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: QType.caption.copyWith(color: c.inkMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                selected ? LucideIcons.circleCheck : LucideIcons.circle,
                size: 22,
                color: selected ? c.brand : c.inkSubtle,
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.payment});
  final PaymentModel payment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = QColors.light;
    final paid = payment.status == 'paid';
    final title = paid
        ? (payment.isTest ? l10n.paymentPaidTest : l10n.payPaid)
        : (payment.method == 'cash'
              ? l10n.payDirectChosen
              : l10n.paymentAwaiting);
    return QCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            paid ? LucideIcons.circleCheck : LucideIcons.clock,
            color: paid ? c.success : c.accent,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: QType.titleS),
                if (!paid && payment.method == 'cash') ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.payDirectChosenHint,
                    style: QType.caption.copyWith(color: c.inkMuted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Saved cards to pay with, preselecting the default one, plus "add card".
class _CardPicker extends ConsumerWidget {
  const _CardPicker({required this.selectedId, required this.onSelected});
  final int? selectedId;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final cardsAsync = ref.watch(savedCardsProvider);
    return cardsAsync.when(
      loading: () => const QSkeleton(height: 60, radius: QRadius.md),
      error: (e, _) => QMessage(compact: true, icon: LucideIcons.wifiOff, title: friendlyApiError(e)),
      data: (cards) {
        if (selectedId == null && cards.isNotEmpty) {
          final pick = cards.firstWhere((c) => c.isDefault, orElse: () => cards.first);
          WidgetsBinding.instance.addPostFrameCallback((_) => onSelected(pick.id));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final card in cards) ...[
              CardTile(card: card, selected: card.id == selectedId, onTap: () => onSelected(card.id)),
              const SizedBox(height: 8),
            ],
            OutlinedButton.icon(
              icon: const Icon(LucideIcons.plus, size: 18),
              label: Text(l10n.addCard),
              onPressed: () async {
                final card = await showAddCardSheet(context, ref);
                if (card != null) onSelected(card.id);
              },
            ),
          ],
        );
      },
    );
  }
}
