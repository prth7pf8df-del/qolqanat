import 'package:flutter/material.dart';

import '../core/media/photos.dart';
import '../core/widgets/common_widgets.dart' show formatPrice;
import '../features/auth/data/auth_models.dart';
import '../features/catalog/data/catalog_repository.dart';
import '../l10n/l10n.dart';
import 'components.dart';
import 'tokens.dart';

const _c = QColors.light;

/// Bundled photo for a category.
String categoryPhoto(CategoryModel c) =>
    Photos.forText([c.slug, c.name, c.localizedName('en'), c.localizedName('ru')]);

/// Bundled photo for a service, falling back to its category.
String servicePhoto(ServiceModel s) => Photos.forText([
  s.slug,
  s.name,
  s.localizedName('en'),
  s.categorySlug,
  s.categoryName,
]);

/// Short price text for a catalogue service.
String servicePriceText(BuildContext context, ServiceModel s) =>
    s.pricingType == 'fixed' && s.basePrice > 0
    ? context.l10n.priceFrom(formatPrice(s.basePrice))
    : context.l10n.priceOnRequest;

/// Square-ish photo tile with the category name over a soft gradient.
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.title,
    required this.photo,
    required this.onTap,
    this.subtitle,
  });
  final String title;
  final String? subtitle;
  final String photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: title,
      child: Pressable(
        child: GestureDetector(
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(QRadius.md),
            child: Stack(
              fit: StackFit.expand,
              children: [
                QPhoto(source: photo, overlay: true),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 11,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          // Long single words (Кондиционеры, Kazakh compounds)
                          // shrink instead of breaking mid-word.
                          var style = QType.label.copyWith(color: Colors.white, fontSize: 13.5, height: 1.2);
                          final scale = MediaQuery.textScalerOf(context);
                          for (final word in title.split(RegExp(r'\s+'))) {
                            final tp = TextPainter(
                              text: TextSpan(text: word, style: style),
                              textDirection: TextDirection.ltr,
                              textScaler: scale,
                              maxLines: 1,
                            )..layout();
                            if (tp.width > constraints.maxWidth * 0.97) {
                              style = style.copyWith(fontSize: (style.fontSize! * constraints.maxWidth * 0.94 / tp.width).clamp(9.0, 13.5));
                            }
                          }
                          return Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: style);
                        },
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: QType.caption.copyWith(color: const Color(0xD9FFFFFF)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Vertical service card for horizontal carousels.
class ServiceTile extends StatelessWidget {
  const ServiceTile({super.key, required this.service, required this.onTap, this.width = 188});
  final ServiceModel service;
  final VoidCallback onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    return SizedBox(
      width: width,
      child: QCard(
        onTap: onTap,
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            QPhoto(source: servicePhoto(service), height: 120, width: double.infinity),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: MediaQuery.textScalerOf(context).scale(38),
                    child: Text(
                      service.localizedName(lang),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: QType.titleS.copyWith(fontSize: 14.5, height: 1.3),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    servicePriceText(context, service),
                    style: QType.label.copyWith(color: _c.brand),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-width service row for lists.
class ServiceRow extends StatelessWidget {
  const ServiceRow({super.key, required this.service, required this.onTap});
  final ServiceModel service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final desc = service.localizedDescription(lang);
    return QCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          QPhoto(source: servicePhoto(service), width: 84, height: 84, radius: QRadius.sm + 2),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.localizedName(lang),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: QType.titleS.copyWith(fontSize: 15),
                ),
                if (desc.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: QType.caption.copyWith(color: _c.inkMuted, fontSize: 12.5),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  servicePriceText(context, service),
                  style: QType.label.copyWith(color: _c.brand),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(Icons.chevron_right_rounded, color: _c.inkSubtle),
        ],
      ),
    );
  }
}

/// Specialist card used on home, search and category screens.
class ProCard extends StatelessWidget {
  const ProCard({super.key, required this.provider, required this.onTap});
  final ProviderProfile provider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = provider;
    final l10n = context.l10n;
    final specialty = p.services.isNotEmpty
        ? p.services.map((s) => s.categoryName).toSet().take(2).join(' · ')
        : l10n.roleProvider;
    final minPrice = p.services
        .where((s) => s.pricingType == 'fixed' && s.price > 0)
        .map((s) => s.price)
        .fold<double?>(null, (m, v) => m == null || v < m ? v : m);
    return QCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          QAvatar(name: p.displayName, url: p.avatar, size: 60),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        p.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: QType.titleS,
                      ),
                    ),
                    if (p.isVerified) ...[
                      const SizedBox(width: 4),
                      Icon(Icons.verified_rounded, size: 17, color: _c.brand, semanticLabel: l10n.verifiedLabel),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  specialty,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: QType.caption.copyWith(color: _c.inkMuted, fontSize: 12.5),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    QRating(rating: p.ratingAvg, count: p.reviewsCount),
                    if (p.experienceYears > 0)
                      Text(l10n.yearsExperience(p.experienceYears), style: QType.caption.copyWith(color: _c.inkMuted)),
                    if (p.distanceKm != null)
                      Text(
                        l10n.kmFromYou(p.distanceKm!.toStringAsFixed(p.distanceKm! < 10 ? 1 : 0)),
                        style: QType.caption.copyWith(color: _c.brand, fontWeight: FontWeight.w600),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (minPrice != null) ...[
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(l10n.fromLabel, style: QType.caption.copyWith(color: _c.inkSubtle)),
                Text(formatPrice(minPrice), style: QType.label.copyWith(color: _c.ink)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Loading placeholder shaped like a [ProCard].
class ProCardSkeleton extends StatelessWidget {
  const ProCardSkeleton({super.key});
  @override
  Widget build(BuildContext context) => const QCard(
    padding: EdgeInsets.all(14),
    child: Row(
      children: [
        QSkeleton(width: 60, height: 60, radius: 30),
        SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              QSkeleton(width: 140, height: 15),
              SizedBox(height: 8),
              QSkeleton(width: 90, height: 12),
              SizedBox(height: 10),
              QSkeleton(width: 120, height: 12),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Compact inline error with a retry link.
class InlineRetry extends StatelessWidget {
  const InlineRetry({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => QMessage(
    compact: true,
    tone: QBadgeKind.danger,
    icon: Icons.wifi_off_rounded,
    title: message,
    action: context.l10n.retry,
    onAction: onRetry,
  );
}

/// Bundled photo for free text such as a service or category name.
String photoForTexts(List<String> texts) => Photos.forText(texts);
