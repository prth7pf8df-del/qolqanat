import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/location/cities.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/common_widgets.dart' show formatPrice, priceUnitLabel, formatDate;
import '../../../ds/components.dart';
import '../../../ds/marketplace.dart';
import '../../../ds/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../auth/data/auth_controller.dart';
import '../../auth/data/auth_models.dart';
import '../../orders/data/orders_repository.dart';
import '../../reviews/data/reviews_repository.dart';
import '../data/providers_repository.dart';

const _c = QColors.light;

class ProviderDetailScreen extends ConsumerWidget {
  final int providerId;
  const ProviderDetailScreen({super.key, required this.providerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providerAsync = ref.watch(providerDetailProvider(providerId));
    final reviewsAsync = ref.watch(providerReviewsProvider(providerId));
    final l10n = context.l10n;

    return providerAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Padding(padding: EdgeInsets.all(QSpace.page), child: ProCardSkeleton()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: QMessage(
          tone: QBadgeKind.danger,
          icon: LucideIcons.wifiOff,
          title: friendlyApiError(error),
          action: l10n.retry,
          onAction: () => ref.invalidate(providerDetailProvider(providerId)),
        ),
      ),
      data: (p) {
        final city = p.city.isNotEmpty ? (cityFromApiName(p.city)?.localizedName(l10n) ?? p.city) : l10n.cityNotSpecified;
        final specialties = p.services.map((s) => s.categoryName).where((s) => s.isNotEmpty).toSet().join(' · ');
        final active = p.services.where((s) => s.isActive).toList();
        void order(ProviderServiceItem s) => context.push('/create-order?providerId=${p.id}&serviceId=${s.serviceId}');

        return Scaffold(
          backgroundColor: _c.surface50,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: _c.forest,
                foregroundColor: Colors.white,
                surfaceTintColor: Colors.transparent,
                systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
              ),
              SliverToBoxAdapter(
                child: Container(
                  decoration: BoxDecoration(
                    color: _c.forest,
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(QRadius.xl)),
                  ),
                  padding: const EdgeInsets.fromLTRB(QSpace.page, 4, QSpace.page, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(color: Color(0x33FFFFFF), shape: BoxShape.circle),
                            child: QAvatar(name: p.displayName, url: p.avatar, size: 76),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.displayName, style: QType.titleL.copyWith(color: Colors.white)),
                                const SizedBox(height: 4),
                                Text(
                                  specialties.isEmpty ? l10n.qolqanatPro : specialties,
                                  style: QType.body.copyWith(color: const Color(0xFFB9D9C7)),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    if (p.isVerified) QBadge(label: l10n.verifiedLabel, kind: QBadgeKind.verified, icon: LucideIcons.badgeCheck, onDark: true),
                                    QBadge(
                                      label: p.isAvailable ? l10n.acceptingOrders : l10n.temporarilyUnavailable,
                                      kind: p.isAvailable ? QBadgeKind.success : QBadgeKind.neutral,
                                      onDark: true,
                                    ),
                                    QBadge(label: city, kind: QBadgeKind.neutral, icon: LucideIcons.mapPin, onDark: true),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _Stat(label: l10n.statRating, value: p.reviewsCount > 0 ? p.ratingAvg.toStringAsFixed(1) : l10n.noRatingYet, icon: Icons.star_rounded),
                          _Stat(label: l10n.statReviews, value: '${p.reviewsCount}'),
                          _Stat(label: l10n.statExperience, value: p.experienceYears > 0 ? l10n.yearsShort(p.experienceYears) : l10n.noRatingYet, last: true),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (p.description.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(QSpace.page, 22, QSpace.page, 0),
                  sliver: SliverList.list(
                    children: [
                      Text(l10n.aboutMe, style: QType.titleM),
                      const SizedBox(height: 8),
                      Text(p.description, style: QType.bodyL.copyWith(color: _c.inkMuted)),
                    ],
                  ),
                ),
              SliverToBoxAdapter(child: QSectionHeader(title: l10n.servicesAndPrices)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: QSpace.page),
                sliver: active.isEmpty
                    ? SliverToBoxAdapter(
                        child: QMessage(compact: true, icon: LucideIcons.hammer, title: l10n.providerNoServices),
                      )
                    : SliverList.separated(
                        itemCount: active.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final s = active[i];
                          final priced = s.pricingType == 'fixed' && s.price > 0;
                          return QCard(
                            onTap: p.isAvailable ? () => order(s) : null,
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                QPhoto(
                                  source: photoForTexts([s.serviceName, s.categoryName]),
                                  width: 56,
                                  height: 56,
                                  radius: QRadius.sm,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(s.serviceName, style: QType.titleS.copyWith(fontSize: 15)),
                                      const SizedBox(height: 2),
                                      Text(
                                        priced ? '${formatPrice(s.price)} ${priceUnitLabel(l10n, s.priceUnit)}' : l10n.priceByAgreement,
                                        style: QType.label.copyWith(color: _c.brand),
                                      ),
                                    ],
                                  ),
                                ),
                                if (p.isAvailable) Icon(LucideIcons.circlePlus, color: _c.forest, size: 28),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              if (p.portfolio.isNotEmpty) ...[
                SliverToBoxAdapter(child: QSectionHeader(title: l10n.portfolio)),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 140,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: QSpace.page),
                      scrollDirection: Axis.horizontal,
                      itemCount: p.portfolio.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (_, i) => GestureDetector(
                        onTap: () => _openPortfolio(context, p.portfolio, i),
                        child: QPhoto(
                          source: p.portfolio[i]['image']?.toString(),
                          width: 180,
                          height: 140,
                          radius: QRadius.md,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              SliverToBoxAdapter(
                child: QSectionHeader(
                  title: l10n.reviews,
                  // Not on your own page as a pro.
                  action: ref.watch(authControllerProvider).user?.providerProfile?.id == p.id ? null : l10n.leaveReview,
                  onAction: () => _leaveReview(context, ref, p),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: QSpace.page),
                sliver: reviewsAsync.when(
                  loading: () => const SliverToBoxAdapter(child: QSkeleton(height: 90, radius: QRadius.md)),
                  error: (e, _) => SliverToBoxAdapter(
                    child: InlineRetry(message: l10n.reviewsLoadError, onRetry: () => ref.invalidate(providerReviewsProvider(providerId))),
                  ),
                  data: (reviews) => reviews.isEmpty
                      ? SliverToBoxAdapter(
                          child: QMessage(compact: true, icon: LucideIcons.messageSquareText, title: l10n.reviewsEmpty),
                        )
                      : SliverList.separated(
                          itemCount: reviews.take(10).length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (_, i) => _ReviewCard(review: reviews[i]),
                        ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
          bottomNavigationBar: active.isEmpty || !p.isAvailable
              ? null
              : QActionBar(
                  child: Row(
                    children: [
                      if ((p.phone ?? '').trim().isNotEmpty) ...[
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                            icon: const Icon(LucideIcons.phone, size: 19),
                            // Shrinks instead of breaking the word on narrow phones.
                            label: FittedBox(fit: BoxFit.scaleDown, child: Text(l10n.call, maxLines: 1)),
                            onPressed: () => _confirmCall(context, p.displayName, p.phone!.trim()),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                          icon: const Icon(LucideIcons.messageCircle, size: 19),
                          // Shrinks instead of breaking the word on narrow phones.
                          label: FittedBox(fit: BoxFit.scaleDown, child: Text(l10n.writeToPro, maxLines: 1)),
                          // Guests are sent to sign in by the router and come back here.
                          onPressed: () => order(active.first),
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.icon, this.last = false});
  final String label;
  final String value;
  final IconData? icon;
  final bool last;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      margin: EdgeInsets.only(right: last ? 0 : 8),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(color: const Color(0x14FFFFFF), borderRadius: BorderRadius.circular(QRadius.sm + 2)),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 16, color: _c.star), const SizedBox(width: 3)],
              Flexible(
                child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: QType.titleS.copyWith(color: Colors.white)),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: QType.caption.copyWith(color: const Color(0xFFB9D9C7), fontSize: 11)),
        ],
      ),
    ),
  );
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});
  final ReviewModel review;
  @override
  Widget build(BuildContext context) {
    final r = review;
        return QCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              QAvatar(name: r.customerName, url: r.customerAvatar, size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.customerName, style: QType.label),
                    if (r.createdAt.isNotEmpty) Text(formatDate(r.createdAt), style: QType.caption.copyWith(color: _c.inkSubtle)),
                  ],
                ),
              ),
              Semantics(
                label: context.l10n.ratingOutOf5(r.rating),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(
                    5,
                    (i) => Icon(i < r.rating ? Icons.star_rounded : Icons.star_outline_rounded, size: 16, color: _c.star),
                  ),
                ),
              ),
            ],
          ),
          if (r.text.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(r.text, style: QType.body.copyWith(color: _c.ink)),
          ],
          if (r.hasPhotos) ...[
            const SizedBox(height: 12),
            _BeforeAfter(review: r),
          ],
        ],
      ),
    );
  }
}

/// The review's "before" and "after" photos side by side; a tap opens them full screen.
class _BeforeAfter extends StatelessWidget {
  const _BeforeAfter({required this.review});
  final ReviewModel review;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // One swipeable list for the viewer: all "before" photos, then all "after".
    final items = [
      for (final u in review.beforePhotos) {'image': u, 'caption': l10n.photoBefore},
      for (final u in review.afterPhotos) {'image': u, 'caption': l10n.photoAfter},
    ];
    Widget column(String label, List<String> photos, int offset) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: QType.caption.copyWith(color: _c.inkMuted, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: () => _openPortfolio(context, items, offset),
                child: Semantics(
                  button: true,
                  label: '$label, ${photos.length} ${l10n.photo}',
                  child: Stack(
                    children: [
                      QPhoto(source: photos.first, height: 120, width: double.infinity, radius: QRadius.sm),
                      if (photos.length > 1)
                        Positioned(
                          right: 6,
                          bottom: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(10)),
                            child: Text('+${photos.length - 1}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
    final before = review.beforePhotos, after = review.afterPhotos;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (before.isNotEmpty) column(l10n.photoBefore, before, 0),
        if (before.isNotEmpty && after.isNotEmpty) const SizedBox(width: 10),
        if (after.isNotEmpty) column(l10n.photoAfter, after, before.length),
      ],
    );
  }
}

/// Asks before dialling, as phone apps do, and shows the number itself.
Future<void> _confirmCall(BuildContext context, String name, String phone) async {
  final l10n = context.l10n;
  final c = QColors.light;
  final go = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    backgroundColor: c.surface0,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(QSpace.page, 0, QSpace.page, 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l10n.callConfirmTitle(name), style: QType.titleM, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          SelectableText(phone, style: QType.titleL.copyWith(color: c.forest), textAlign: TextAlign.center),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(LucideIcons.phone, size: 19),
            label: Text(l10n.call),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: phone));
              Navigator.pop(ctx, false);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.phoneCopied)));
            },
            icon: const Icon(LucideIcons.copy, size: 18),
            label: Text(l10n.copyNumber),
          ),
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
        ]),
      ),
    ),
  );
  if (go != true) return;
  final ok = await launchUrl(Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^0-9+]'), '')));
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.callFailed)));
  }
}

/// Full-screen, swipeable view of a specialist's portfolio photos.
void _openPortfolio(BuildContext context, List<dynamic> items, int initial) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => _PortfolioViewer(items: items, initial: initial),
    ),
  );
}

class _PortfolioViewer extends StatefulWidget {
  const _PortfolioViewer({required this.items, required this.initial});
  final List<dynamic> items;
  final int initial;

  @override
  State<_PortfolioViewer> createState() => _PortfolioViewerState();
}

class _PortfolioViewerState extends State<_PortfolioViewer> {
  late final PageController _pages = PageController(initialPage: widget.initial);
  late int _index = widget.initial;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final caption = widget.items[_index]['caption']?.toString() ?? '';
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        // The theme's title style sets a dark ink colour; force white here.
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
        title: Text('${_index + 1} / ${widget.items.length}'),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pages,
              itemCount: widget.items.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => InteractiveViewer(
                maxScale: 4,
                child: Center(
                  child: QPhoto(source: widget.items[i]['image']?.toString(), fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          if (caption.isNotEmpty)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(QSpace.page, 12, QSpace.page, 16),
                child: Text(caption, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 15)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Opens the review form for this pro's most recent completed order of the
/// customer that has no review yet. Reviews need a real completed order, so
/// without one it explains that instead.
Future<void> _leaveReview(BuildContext context, WidgetRef ref, ProviderProfile p) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final user = ref.read(authControllerProvider).user;
  if (user == null) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.reviewSignInFirst)));
    context.push('/login?from=${Uri.encodeComponent('/provider/${p.id}')}');
    return;
  }
  List<OrderModel> done = const [];
  try {
    done = await ref.read(ordersRepositoryProvider).getMyOrders(status: 'completed', asProvider: false);
  } catch (_) {}
  if (!context.mounted) return;
  final order = done.where((o) => o.providerId == p.id && !o.hasReview).firstOrNull;
  if (order != null) {
    await context.push('/review/${order.id}?providerId=${p.id}');
    ref.invalidate(providerReviewsProvider(p.id));
    ref.invalidate(providerDetailProvider(p.id));
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(QSpace.page, 0, QSpace.page, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.reviewNeedsOrderTitle, style: QType.titleL),
            const SizedBox(height: 8),
            Text(l10n.reviewNeedsOrderBody, style: QType.body.copyWith(color: _c.inkMuted)),
            const SizedBox(height: 18),
            if (p.isAvailable && p.services.any((s) => s.isActive))
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    final s = p.services.firstWhere((s) => s.isActive);
                    context.push('/create-order?providerId=${p.id}&serviceId=${s.serviceId}');
                  },
                  child: Text(l10n.requestTitle),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
