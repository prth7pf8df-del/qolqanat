import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:intl/intl.dart';

import '../../ds/components.dart';
import '../../ds/tokens.dart';
import '../../l10n/l10n.dart';

/// Full-screen loading state: a few shimmering rows shaped like content.
class LoadingView extends StatelessWidget {
  final String? message;
  const LoadingView({super.key, this.message});
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.hasBoundedHeight && constraints.maxHeight < 160) {
          return const Center(child: SizedBox(width: 180, child: QSkeleton(height: 34)));
        }
        return ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(QSpace.page),
          children: [
            if (message != null) ...[
              Text(message!, style: QType.body.copyWith(color: QColors.light.inkMuted)),
              const SizedBox(height: 16),
            ],
            const QSkeleton(height: 18, width: 160),
            const SizedBox(height: 16),
            for (var i = 0; i < 3; i++) ...[
              const QSkeleton(height: 92, radius: QRadius.md),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }
}

/// Full-screen error with a retry button.
class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const ErrorView({super.key, required this.message, this.onRetry});
  @override
  Widget build(BuildContext context) => QMessage(
    tone: QBadgeKind.danger,
    icon: LucideIcons.cloudOff,
    title: message,
    action: onRetry == null ? null : context.l10n.retry,
    onAction: onRetry,
  );
}

/// Full-screen empty state with an optional action widget.
class EmptyView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;
  const EmptyView({super.key, required this.icon, required this.title, this.subtitle, this.action});
  @override
  Widget build(BuildContext context) {
    const c = QColors.light;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(color: c.brandTint, shape: BoxShape.circle),
                child: Icon(icon, size: 32, color: c.brand),
              ),
              const SizedBox(height: 18),
              Text(title, textAlign: TextAlign.center, style: QType.titleM),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(subtitle!, textAlign: TextAlign.center, style: QType.body.copyWith(color: c.inkMuted)),
              ],
              if (action != null) ...[const SizedBox(height: 20), action!],
            ],
          ),
        ),
      ),
    );
  }
}

/// Section heading inside padded screens.
class SectionTitle extends StatelessWidget {
  final String title;
  final String? actionText;
  final VoidCallback? onAction;
  const SectionTitle({super.key, required this.title, this.actionText, this.onAction});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(title, style: QType.titleM)),
      if (actionText != null) TextButton(onPressed: onAction, child: Text(actionText!)),
    ],
  );
}

/// Order or payment status as a coloured pill.
class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final kind = switch (status) {
      'pending' => QBadgeKind.warning,
      'accepted' || 'in_progress' => QBadgeKind.verified,
      'completed' || 'paid' => QBadgeKind.success,
      'cancelled' || 'failed' => QBadgeKind.danger,
      _ => QBadgeKind.neutral,
    };
    return QBadge(label: statusLabel(context.l10n, status), kind: kind);
  }
}

String formatPrice(dynamic price) {
  if (price == null) return '';
  final p = price is num ? price : num.tryParse(price.toString()) ?? 0;
  // Thin groups as people write tenge amounts: 12 500 ₸.
  final digits = p.round().abs().toString();
  final out = StringBuffer(p < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write('\u202F');
    out.write(digits[i]);
  }
  return '$out ₸';
}

String formatDate(String? iso) {
  if (iso == null || iso.isEmpty) return '';
  final dt = DateTime.tryParse(iso);
  if (dt == null) return iso;
  return DateFormat(
    'd MMM y, HH:mm',
    AppL10n.current.localeName,
  ).format(dt.toLocal());
}

/// The backend stores price units as Russian text ('за услугу', 'за час',
/// 'за м²'); this shows them in the app language and keeps any other
/// value as it is.
String priceUnitLabel(AppLocalizations l10n, String raw) =>
    switch (raw.trim().toLowerCase()) {
      'за услугу' => l10n.perService,
      'за час' => l10n.perHour,
      'за м²' || 'за м2' => l10n.perSquareMeter,
      _ => raw,
    };

/// Localized label for an order or payment status code from the API.
String statusLabel(AppLocalizations l10n, String status) => switch (status) {
  'pending' => l10n.statusPending,
  'accepted' => l10n.statusAccepted,
  'in_progress' => l10n.statusInProgress,
  'completed' => l10n.statusCompleted,
  'cancelled' => l10n.statusCancelled,
  'paid' => l10n.statusPaid,
  'failed' => l10n.statusPaymentFailed,
  'refunded' => l10n.statusRefunded,
  _ => status,
};
