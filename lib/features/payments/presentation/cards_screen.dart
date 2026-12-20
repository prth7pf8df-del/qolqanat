import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/network/api_client.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../ds/components.dart';
import '../../../ds/tokens.dart';
import '../../../l10n/l10n.dart';
import '../data/payments_repository.dart';

const _c = QColors.light;

/// The customer's saved cards. Only a test provider exists for now, so the
/// screen says so plainly and nothing is ever charged.
class CardsScreen extends ConsumerWidget {
  const CardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final cardsAsync = ref.watch(savedCardsProvider);
    return Scaffold(
      backgroundColor: _c.surface50,
      appBar: AppBar(title: Text(l10n.myCards)),
      body: cardsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => QMessage(
          icon: LucideIcons.wifiOff,
          title: friendlyApiError(e),
          action: l10n.retry,
          onAction: () => ref.invalidate(savedCardsProvider),
        ),
        data: (cards) => ListView(
          padding: const EdgeInsets.fromLTRB(QSpace.page, 12, QSpace.page, 24),
          children: [
            const TestModeBanner(),
            const SizedBox(height: 16),
            if (cards.isEmpty)
              QMessage(
                compact: true,
                icon: LucideIcons.creditCard,
                title: l10n.cardsEmpty,
                message: l10n.cardsEmptyHint,
              ),
            for (final card in cards) ...[
              CardTile(
                card: card,
                trailing: PopupMenuButton<String>(
                  icon: Icon(LucideIcons.ellipsisVertical, color: _c.inkMuted),
                  onSelected: (v) async {
                    final repo = ref.read(paymentsRepositoryProvider);
                    try {
                      if (v == 'default') await repo.makeDefault(card.id);
                      if (v == 'delete') {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text(l10n.cardDeleteConfirm),
                            content: Text('${card.brandName} •••• ${card.last4}'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
                              FilledButton(
                                style: FilledButton.styleFrom(backgroundColor: _c.danger),
                                onPressed: () => Navigator.pop(ctx, true),
                                child: Text(l10n.cardDelete),
                              ),
                            ],
                          ),
                        );
                        if (ok != true) return;
                        await repo.deleteCard(card.id);
                      }
                      ref.invalidate(savedCardsProvider);
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
                      }
                    }
                  },
                  itemBuilder: (_) => [
                    if (!card.isDefault) PopupMenuItem(value: 'default', child: Text(l10n.cardMakeDefault)),
                    PopupMenuItem(value: 'delete', child: Text(l10n.cardDelete)),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 6),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              icon: const Icon(LucideIcons.plus, size: 18),
              label: Text(l10n.addCard),
              onPressed: () => showAddCardSheet(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}

/// Says plainly that cards are in test mode and what is stored.
class TestModeBanner extends StatelessWidget {
  const TestModeBanner({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF4E0),
      borderRadius: BorderRadius.circular(QRadius.md),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(LucideIcons.flaskConical, size: 20, color: _c.accent),
        const SizedBox(width: 10),
        Expanded(child: Text(context.l10n.cardsTestBanner, style: QType.body.copyWith(color: _c.ink))),
      ],
    ),
  );
}

class CardTile extends StatelessWidget {
  const CardTile({super.key, required this.card, this.trailing, this.selected = false, this.onTap});
  final SavedCardModel card;
  final Widget? trailing;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: _c.surface0,
      borderRadius: BorderRadius.circular(QRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(QRadius.md),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(QRadius.md),
            border: Border.all(color: selected ? _c.brand : _c.line, width: selected ? 1.6 : 1),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: _c.forest, borderRadius: BorderRadius.circular(6)),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(card.brandName, style: QType.label.copyWith(color: Colors.white, fontSize: 11)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('•••• ${card.last4}', style: QType.titleS),
                    const SizedBox(height: 2),
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(l10n.cardExpires(card.expiry), style: QType.caption.copyWith(color: _c.inkMuted)),
                        if (card.isDefault) QBadge(label: l10n.cardDefault, kind: QBadgeKind.neutral),
                      ],
                    ),
                  ],
                ),
              ),
              if (selected) Padding(padding: const EdgeInsets.only(right: 8), child: Icon(LucideIcons.circleCheck, color: _c.brand)),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks for the number and expiry, checks them on the phone, and sends only
/// the brand, last four digits and expiry. Returns the saved card.
Future<SavedCardModel?> showAddCardSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<SavedCardModel>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _AddCardSheet(),
  ).then((card) {
    if (card != null) ref.invalidate(savedCardsProvider);
    return card;
  });
}

class _AddCardSheet extends ConsumerStatefulWidget {
  const _AddCardSheet();
  @override
  ConsumerState<_AddCardSheet> createState() => _AddCardSheetState();
}

class _AddCardSheetState extends ConsumerState<_AddCardSheet> {
  final _form = GlobalKey<FormState>();
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    // Clear the number from memory as soon as the sheet closes.
    _number.clear();
    _number.dispose();
    _expiry.dispose();
    super.dispose();
  }

  String get _digits => _number.text.replaceAll(RegExp(r'\D'), '');

  (int, int)? _parseExpiry() {
    final m = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(_expiry.text.trim());
    if (m == null) return null;
    final month = int.parse(m.group(1)!);
    final year = 2000 + int.parse(m.group(2)!);
    if (month < 1 || month > 12) return null;
    final now = DateTime.now();
    if (year < now.year || (year == now.year && month < now.month) || year > now.year + 20) return null;
    return (month, year);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final exp = _parseExpiry()!;
    setState(() => _saving = true);
    try {
      final digits = _digits;
      final card = await ref.read(paymentsRepositoryProvider).addCard(
            brand: cardBrandOf(digits),
            last4: digits.substring(digits.length - 4),
            expMonth: exp.$1,
            expYear: exp.$2,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.cardAdded)));
      Navigator.pop(context, card);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(QSpace.page, 0, QSpace.page, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.addCard, style: QType.titleL),
              const SizedBox(height: 12),
              const TestModeBanner(),
              const SizedBox(height: 16),
              TextFormField(
                controller: _number,
                autofocus: true,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.creditCardNumber],
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(19), _CardNumberFormatter()],
                decoration: InputDecoration(labelText: l10n.cardNumber, prefixIcon: const Icon(LucideIcons.creditCard, size: 20)),
                validator: (_) => luhnValid(_digits) ? null : l10n.cardNumberInvalid,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _expiry,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.creditCardExpirationDate],
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4), _ExpiryFormatter()],
                decoration: InputDecoration(labelText: l10n.cardExpiry, hintText: '12/29', prefixIcon: const Icon(LucideIcons.calendar, size: 20)),
                validator: (_) => _parseExpiry() == null ? l10n.cardExpiryInvalid : null,
              ),
              const SizedBox(height: 20),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(l10n.addCard),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "4242424242424242" → "4242 4242 4242 4242". Runs after digitsOnly.
class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final d = newValue.text.replaceAll(' ', '');
    final b = StringBuffer();
    for (var i = 0; i < d.length; i++) {
      if (i > 0 && i % 4 == 0) b.write(' ');
      b.write(d[i]);
    }
    final t = b.toString();
    return TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
  }
}

/// "1229" → "12/29". Runs after digitsOnly.
class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final d = newValue.text.replaceAll('/', '');
    final t = d.length > 2 ? '${d.substring(0, 2)}/${d.substring(2)}' : d;
    return TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
  }
}
