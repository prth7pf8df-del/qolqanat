import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import 'service_artwork.dart';
import '../../l10n/l10n.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      onPressed: loading ? null : onPressed,
      icon: loading
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Icon(icon ?? Icons.arrow_forward_rounded, size: 18),
      label: Text(label),
    ),
  );
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon ?? Icons.arrow_forward_rounded, size: 18),
      label: Text(label),
    ),
  );
}

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.prefixIcon,
    this.keyboardType,
    this.validator,
    this.obscureText = false,
    this.maxLines = 1,
    this.onChanged,
  });
  final TextEditingController? controller;
  final String? label, hint;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final bool obscureText;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    validator: validator,
    obscureText: obscureText,
    maxLines: maxLines,
    onChanged: onChanged,
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
    ),
  );
}

class SearchBarField extends StatelessWidget {
  const SearchBarField({
    super.key,
    this.controller,
    this.hint,
    this.onSubmitted,
    this.onChanged,
  });
  final TextEditingController? controller;
  final String? hint;
  final ValueChanged<String>? onSubmitted, onChanged;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onSubmitted: onSubmitted,
    onChanged: onChanged,
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      hintText: hint ?? context.l10n.navSearch,
      prefixIcon: const Icon(Icons.search_rounded),
      filled: true,
      fillColor: AppColors.surface,
    ),
  );
}

class QolqanatFilterChip extends StatelessWidget {
  const QolqanatFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  @override
  Widget build(BuildContext context) => FilterChip(
    label: Text(label),
    selected: selected,
    onSelected: onSelected,
    showCheckmark: false,
    side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
    backgroundColor: AppColors.surface,
    selectedColor: AppColors.mint,
    labelStyle: TextStyle(
      color: selected ? AppColors.primaryDark : AppColors.text,
      fontWeight: FontWeight.w600,
    ),
  );
}

class RatingWidget extends StatelessWidget {
  const RatingWidget({super.key, required this.rating, this.count});
  final String rating;
  final String? count;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(Icons.star_rounded, size: 16, color: Color(0xFFE3A008)),
      const SizedBox(width: 3),
      Text(rating, style: const TextStyle(fontWeight: FontWeight.w700)),
      if (count != null)
        Text(
          ' ($count)',
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
    ],
  );
}

class PriceLabel extends StatelessWidget {
  const PriceLabel({super.key, required this.price, this.caption});
  final String price;
  final String? caption;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        price,
        style: const TextStyle(
          color: AppColors.primaryDark,
          fontWeight: FontWeight.w700,
        ),
      ),
      if (caption != null)
        Text(
          caption!,
          style: const TextStyle(color: AppColors.muted, fontSize: 11),
        ),
    ],
  );
}

class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.title,
    required this.detail,
    required this.price,
    this.imageAsset,
    this.imageFit = BoxFit.cover,
    this.onTap,
  });
  final String title, detail, price;
  final String? imageAsset;
  final BoxFit imageFit;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ServiceArtwork(
              assetPath: imageAsset,
              width: 88,
              height: 84,
              fit: imageFit,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            PriceLabel(price: price),
          ],
        ),
      ),
    ),
  );
}

class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.imageAsset,
    this.iconAsset,
  });
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final String? imageAsset;
  final String? iconAsset;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: SizedBox(
      width: 96,
      child: Column(
        children: [
          Container(
            width: 88,
            height: 70,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.all(7),
            child: Stack(
              children: [
                Positioned.fill(
                  child: imageAsset == null
                      ? Icon(icon, color: AppColors.primary, size: 24)
                      : ServiceArtwork(assetPath: imageAsset, borderRadius: 8),
                ),
                if (iconAsset != null && iconAsset!.isNotEmpty)
                  Positioned(
                    right: 2,
                    bottom: 2,
                    child: Container(
                      width: 25,
                      height: 25,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Image.asset(iconAsset!, fit: BoxFit.contain),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              height: 1.15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

class SpecialistCard extends StatelessWidget {
  const SpecialistCard({
    super.key,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.location,
    this.imageUrl,
    this.onTap,
  });
  final String name, specialty, rating, location;
  final String? imageUrl;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.mint,
              backgroundImage: imageUrl?.isNotEmpty == true
                  ? NetworkImage(imageUrl!)
                  : null,
              onBackgroundImageError: imageUrl?.isNotEmpty == true
                  ? (_, _) {}
                  : null,
              child: imageUrl?.isNotEmpty == true
                  ? null
                  : const Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.primaryDark,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    specialty,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      if (double.tryParse(rating) != null)
                        RatingWidget(rating: rating)
                      else
                        Text(
                          rating,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      ),
    ),
  );
}

class LoadingSkeleton extends StatelessWidget {
  const LoadingSkeleton({
    super.key,
    this.height = 72,
    this.width = double.infinity,
  });
  final double height, width;
  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.border),
    ),
  );
}

class LoadingView extends StatelessWidget {
  final String? message;
  const LoadingView({super.key, this.message});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.hasBoundedHeight && constraints.maxHeight < 140) {
                return const SizedBox(
                  width: 170,
                  child: LoadingSkeleton(height: 34),
                );
              }
              return const SizedBox(
                width: 220,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LoadingSkeleton(height: 12, width: 150),
                    SizedBox(height: 10),
                    LoadingSkeleton(height: 54),
                    SizedBox(height: 10),
                    LoadingSkeleton(height: 54),
                  ],
                ),
              );
            },
          ),
          if (message != null) ...[
            const SizedBox(height: 12),
            Text(message!, style: const TextStyle(color: AppColors.muted)),
          ],
        ],
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const ErrorView({super.key, required this.message, this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline,
                size: 24,
                color: AppColors.danger,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: onRetry,
                child: Text(context.l10n.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;
  const EmptyView({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.mint.withValues(alpha: .35),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 24, color: AppColors.primary),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                style: const TextStyle(color: AppColors.muted),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

typedef EmptyState = EmptyView;

class SectionTitle extends StatelessWidget {
  final String title;
  final String? actionText;
  final VoidCallback? onAction;
  const SectionTitle({
    super.key,
    required this.title,
    this.actionText,
    this.onAction,
  });
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
        if (actionText != null)
          TextButton(onPressed: onAction, child: Text(actionText!)),
      ],
    );
  }
}

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final label = statusLabel(context.l10n, status);
    final color = switch (status) {
      'pending' => AppColors.warning,
      'accepted' => AppColors.primary,
      'in_progress' => AppColors.primaryDark,
      'completed' || 'paid' => AppColors.success,
      'cancelled' || 'failed' => AppColors.danger,
      _ => AppColors.muted,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

String formatPrice(dynamic price) {
  if (price == null) return '';
  final p = price is num ? price : num.tryParse(price.toString()) ?? 0;
  if (p % 1 == 0) return '${p.toInt()} ₸';
  return '${p.toStringAsFixed(0)} ₸';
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
