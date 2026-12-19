import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/media/photos.dart';
import '../../../core/network/api_client.dart';
import '../../../ds/components.dart';
import '../../../ds/marketplace.dart';
import '../../../ds/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../auth/data/auth_controller.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../location/data/location_controller.dart';
import '../../providers/data/providers_repository.dart';
import 'app_shell.dart';

const _c = QColors.light;

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = ref.watch(locationControllerProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final servicesAsync = ref.watch(servicesProvider(null));
    final providerQuery = ProviderQuery({
      'available': 'true',
      ...location.toProviderParams(),
    });
    final providersAsync = ref.watch(providersListProvider(providerQuery));
    final auth = ref.watch(authControllerProvider);
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;

    void openSearch() =>
        ref.read(shellTabProvider.notifier).state = ShellTab.search;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _c.surface50,
        body: Stack(
          children: [
            RefreshIndicator(
              color: _c.brand,
              onRefresh: () async {
                ref.invalidate(categoriesProvider);
                ref.invalidate(servicesProvider(null));
                ref.invalidate(providersListProvider(providerQuery));
              },
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: _Header(
                      locationLabel: location.label(l10n),
                      greeting: _greeting(context, auth.user?.firstName),
                      signedIn: auth.isAuthenticated,
                      onLocation: () => context.push('/address-select'),
                      onSearch: openSearch,
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      QSpace.page,
                      20,
                      QSpace.page,
                      0,
                    ),
                    sliver: SliverToBoxAdapter(child: _TrustStrip()),
                  ),
                  SliverToBoxAdapter(
                    child: QSectionHeader(
                      title: l10n.categories,
                      action: l10n.seeAll,
                      onAction: () => context.push('/categories'),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: QSpace.page,
                    ),
                    sliver: categoriesAsync.when(
                      loading: () => _gridSkeleton(),
                      error: (e, _) => SliverToBoxAdapter(
                        child: InlineRetry(
                          message: friendlyApiError(e),
                          onRetry: () => ref.invalidate(categoriesProvider),
                        ),
                      ),
                      data: (all) {
                        final roots = all
                            .where((c) => c.parentId == null)
                            .take(6)
                            .toList();
                        if (roots.isEmpty) {
                          return SliverToBoxAdapter(
                            child: QMessage(
                              compact: true,
                              icon: LucideIcons.layoutGrid,
                              title: l10n.categoriesNotFound,
                            ),
                          );
                        }
                        return SliverGrid.builder(
                          gridDelegate: _gridDelegate,
                          itemCount: roots.length,
                          itemBuilder: (context, i) {
                            final c = roots[i];
                            return CategoryTile(
                              title: c.localizedName(lang),
                              photo: categoryPhoto(c),
                              onTap: () => context.push(
                                '/category/${c.slug}',
                                extra: c.localizedName(lang),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      QSpace.page,
                      24,
                      QSpace.page,
                      0,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: _AiCard(onTap: () => context.push('/assistant')),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: QSectionHeader(
                      title: l10n.popularServices,
                      action: l10n.seeAll,
                      onAction: () => context.push('/categories'),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: servicesAsync.when(
                      loading: () => SizedBox(
                        height: 214,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: QSpace.page,
                          ),
                          scrollDirection: Axis.horizontal,
                          itemCount: 3,
                          separatorBuilder: (_, _) => const SizedBox(width: 12),
                          itemBuilder: (_, _) => const QSkeleton(
                            width: 188,
                            height: 214,
                            radius: QRadius.md,
                          ),
                        ),
                      ),
                      error: (e, _) => Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: QSpace.page,
                        ),
                        child: InlineRetry(
                          message: friendlyApiError(e),
                          onRetry: () => ref.invalidate(servicesProvider(null)),
                        ),
                      ),
                      data: (all) {
                        final items = all.take(10).toList();
                        if (items.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: QSpace.page,
                            ),
                            child: QMessage(
                              compact: true,
                              icon: LucideIcons.wrench,
                              title: l10n.servicesNotFound,
                            ),
                          );
                        }
                        return SizedBox(
                          height:
                              182 +
                              MediaQuery.textScalerOf(context).scale(14.5) *
                                  2.6 +
                              MediaQuery.textScalerOf(context).scale(16),
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(
                              QSpace.page,
                              0,
                              QSpace.page,
                              8,
                            ),
                            scrollDirection: Axis.horizontal,
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, i) => ServiceTile(
                              service: items[i],
                              onTap: () =>
                                  context.push('/service/${items[i].id}'),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: QSectionHeader(
                      title: location.hasCoordinates
                          ? l10n.prosNearby
                          : l10n.prosInCity,
                      subtitle: location.label(l10n),
                      action: l10n.seeAll,
                      onAction: openSearch,
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: QSpace.page,
                    ),
                    sliver: providersAsync.when(
                      loading: () => SliverList.separated(
                        itemCount: 2,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, _) => const ProCardSkeleton(),
                      ),
                      error: (e, _) => SliverToBoxAdapter(
                        child: InlineRetry(
                          message: friendlyApiError(e),
                          onRetry: () => ref.invalidate(
                            providersListProvider(providerQuery),
                          ),
                        ),
                      ),
                      data: (all) {
                        final items = all.take(5).toList();
                        if (items.isEmpty) {
                          return SliverToBoxAdapter(
                            child: QMessage(
                              compact: true,
                              icon: LucideIcons.userSearch,
                              title: l10n.prosEmptyTitle,
                              message: location.hasCoordinates
                                  ? l10n.prosEmptyNearbyHint
                                  : l10n.prosEmptyCityHint,
                              action: l10n.changeLocation,
                              onAction: () => context.push('/address-select'),
                            ),
                          );
                        }
                        return SliverList.separated(
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, i) => ProCard(
                            provider: items[i],
                            onTap: () =>
                                context.push('/provider/${items[i].id}'),
                          ),
                        );
                      },
                    ),
                  ),
                  if (auth.user?.activeRole != 'provider')
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        QSpace.page,
                        28,
                        QSpace.page,
                        0,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: _ProBanner(
                          onTap: () => auth.isAuthenticated
                              ? ref.read(shellTabProvider.notifier).state =
                                    ShellTab.profile
                              : context.push('/register?role=provider'),
                        ),
                      ),
                    ),
                  // Room for the floating navigation bar.
                  const SliverToBoxAdapter(child: SizedBox(height: 120)),
                ],
              ),
            ),
            // Keeps the clock and icons readable once the header scrolls away.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: MediaQuery.paddingOf(context).top,
              child: ColoredBox(color: _c.forest),
            ),
          ],
        ),
      ),
    );
  }

  static const _gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 3,
    mainAxisSpacing: 10,
    crossAxisSpacing: 10,
    childAspectRatio: 0.86,
  );

  static Widget _gridSkeleton() => SliverGrid.builder(
    gridDelegate: _gridDelegate,
    itemCount: 6,
    itemBuilder: (_, _) => const QSkeleton(radius: QRadius.md),
  );

  static String _greeting(BuildContext context, String? name) {
    final l10n = context.l10n;
    final hour = DateTime.now().hour;
    final base = hour < 12
        ? l10n.greetMorning
        : hour < 18
        ? l10n.greetDay
        : l10n.greetEvening;
    final first = name?.trim() ?? '';
    return first.isEmpty ? base : '$base, $first';
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.locationLabel,
    required this.greeting,
    required this.signedIn,
    required this.onLocation,
    required this.onSearch,
  });
  final String locationLabel;
  final String greeting;
  final bool signedIn;
  final VoidCallback onLocation;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      decoration: BoxDecoration(
        color: _c.forest,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(QRadius.xl),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Quiet brand texture: a large leaf-like ring in the corner.
          Positioned(
            right: -70,
            top: -40,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x1A43A879), width: 38),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              QSpace.page,
              top + 12,
              QSpace.page,
              24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Semantics(
                          button: true,
                          label: '${l10n.settingsCity}: $locationLabel',
                          child: GestureDetector(
                            onTap: onLocation,
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
                              decoration: BoxDecoration(
                                color: const Color(0x1FFFFFFF),
                                borderRadius: BorderRadius.circular(
                                  QRadius.pill,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    LucideIcons.mapPin,
                                    size: 17,
                                    color: Color(0xFF9BD8B6),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      locationLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: QType.label.copyWith(
                                        color: Colors.white,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    LucideIcons.chevronDown,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (signedIn)
                      QGlassButton(
                        dark: true,
                        icon: LucideIcons.bell,
                        tooltip: l10n.notifications,
                        onPressed: () => context.push('/notifications'),
                      )
                    else
                      TextButton(
                        onPressed: () => context.push('/login'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: const Color(0x1FFFFFFF),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          minimumSize: const Size(0, 40),
                        ),
                        child: Text(l10n.signIn),
                      ),
                  ],
                ),
                const SizedBox(height: 26),
                Text(
                  greeting,
                  style: QType.body.copyWith(color: const Color(0xFFB9D9C7)),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.heroTitle,
                  style: QType.display.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 20),
                QSearchField(
                  hint: l10n.homeSearchHint,
                  onTap: onSearch,
                  trailing: IconButton(
                    tooltip: l10n.searchByPhoto,
                    onPressed: () => context.push('/vision'),
                    icon: Icon(LucideIcons.camera, color: QColors.light.brand),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustStrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget item(IconData icon, String text) => Expanded(
      child: Row(
        children: [
          Icon(icon, size: 18, color: _c.brand),
          const SizedBox(width: 6),
          Flexible(
            child: LayoutBuilder(
              builder: (context, constraints) => Text(
                text,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: fitWords(
                  context,
                  text,
                  QType.caption.copyWith(
                    color: _c.inkMuted,
                    height: 1.25,
                    fontWeight: FontWeight.w500,
                  ),
                  constraints.maxWidth,
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return Row(
      children: [
        item(LucideIcons.shieldCheck, l10n.trustVerified),
        const SizedBox(width: 8),
        item(LucideIcons.banknote, l10n.trustPrice),
        const SizedBox(width: 8),
        item(LucideIcons.messagesSquare, l10n.trustChat),
      ],
    );
  }
}

class _AiCard extends StatelessWidget {
  const _AiCard({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return QCard(
      onTap: onTap,
      color: _c.brandTint,
      shadow: false,
      border: false,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: _c.forest,
              borderRadius: BorderRadius.circular(QRadius.md),
            ),
            child: const Icon(
              LucideIcons.sparkles,
              color: Color(0xFF9BD8B6),
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.aiEntryTitle, style: QType.titleS),
                const SizedBox(height: 4),
                Text(
                  l10n.aiEntrySubtitle,
                  style: QType.caption.copyWith(
                    color: _c.inkMuted,
                    fontSize: 12.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(LucideIcons.arrowRight, color: _c.forest),
        ],
      ),
    );
  }
}

class _ProBanner extends StatelessWidget {
  const _ProBanner({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return QCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 168),
        child: Stack(
          children: [
            const Positioned.fill(child: QPhoto(source: Photos.proBanner)),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xF0123D2B),
                      Color(0x99123D2B),
                      Color(0x00123D2B),
                    ],
                    stops: [0, 0.55, 1],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.proBannerTitle,
                    style: QType.titleL.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: 210,
                    child: Text(
                      l10n.proBannerSubtitle,
                      style: QType.caption.copyWith(
                        color: const Color(0xE6FFFFFF),
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(QRadius.pill),
                    ),
                    child: Text(
                      l10n.proBannerAction,
                      style: QType.label.copyWith(
                        color: _c.forest,
                        fontSize: 13,
                      ),
                    ),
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
