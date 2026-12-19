import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../orders/data/orders_repository.dart';
import '../data/payments_repository.dart';
import '../../../l10n/l10n.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  final int orderId;
  const PaymentScreen({super.key, required this.orderId});
  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  String _method = 'card_test';
  bool _loading = false;
  PaymentModel? _payment;

  Future<void> _createAndPay(double amount) async {
    setState(() => _loading = true);
    try {
      final repo = ref.read(paymentsRepositoryProvider);
      var p = await repo.create(widget.orderId, _method);
      if (_method == 'card_test' && p.status != 'paid') {
        p = await repo.pay(p.id);
      }
      setState(() => _payment = p);
      ref.invalidate(paymentsListProvider);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(p.status == 'paid' ? context.l10n.paymentTestDone : context.l10n.paymentMethodSaved)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderAsync = ref.watch(orderDetailProvider(widget.orderId));
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.payment)),
      body: orderAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: friendlyApiError(e)),
        data: (order) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(context.l10n.amountDue, style: const TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 6),
                  Text(formatPrice(order.price), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.primary)),
                  const SizedBox(height: 8),
                  Text('${context.l10n.orderNumber(order.id)} • ${order.serviceName}'),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.softGreen, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(LucideIcons.info, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(context.l10n.paymentTestNotice, style: const TextStyle(color: Color(0xFF6A5200), height: 1.35))),
              ]),
            ),
            const SizedBox(height: 20),
            Text(context.l10n.paymentMethod, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            RadioListTile<String>(value: 'card_test', groupValue: _method, onChanged: (v) => setState(() => _method = v!), title: Text(context.l10n.paymentTestCard), subtitle: Text(context.l10n.paymentTestCardHint)),
            RadioListTile<String>(value: 'cash', groupValue: _method, onChanged: (v) => setState(() => _method = v!), title: Text(context.l10n.paymentCash), subtitle: Text(context.l10n.paymentCashHint)),
            const SizedBox(height: 12),
            if (_payment != null) ...[
              Card(child: ListTile(
                leading: Icon(_payment!.status == 'paid' ? LucideIcons.circleCheck : LucideIcons.clock, color: _payment!.status == 'paid' ? AppColors.success : AppColors.accent),
                title: Text(_payment!.status == 'paid' ? context.l10n.paymentPaidTest : context.l10n.paymentAwaiting),
                subtitle: Text(_payment!.note),
              )),
              const SizedBox(height: 12),
            ],
            ElevatedButton(
              onPressed: _loading ? null : () => _createAndPay(order.price),
              child: _loading ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(_method == 'cash' ? context.l10n.paymentSaveMethod : context.l10n.paymentPayTest),
            ),
          ],
        ),
      ),
    );
  }
}
