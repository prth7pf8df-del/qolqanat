import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/service_artwork.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../location/data/location_controller.dart';
import '../../providers/data/providers_repository.dart';
import '../../auth/data/auth_models.dart';
import 'app_shell.dart';
import '../../auth/data/auth_controller.dart';
import '../../../l10n/l10n.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedLocation = ref.watch(locationControllerProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final servicesAsync = ref.watch(servicesProvider(null));
    final providerParams = <String, String?>{
      'available': 'true',
      ...selectedLocation.toProviderParams(),
    };
    final providersAsync = ref.watch(providersListProvider(ProviderQuery(providerParams)));
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final location = selectedLocation.label(l10n);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(categoriesProvider);
            ref.invalidate(servicesProvider(null));
            ref.invalidate(providersListProvider(ProviderQuery(providerParams)));
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.softGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(6),
                    child: Image.asset('assets/images/app_icon_1024.png', fit: BoxFit.contain),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('Qolqanat', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.6, color: AppColors.primary)),
                  ),
                  if (ref.watch(authControllerProvider.select((s) => s.isAuthenticated)))
                    IconButton(
                      onPressed: () => context.push('/notifications'),
                      tooltip: l10n.notifications,
                      icon: const Icon(Icons.notifications_none_rounded),
                      style: IconButton.styleFrom(backgroundColor: AppColors.surfaceMuted, foregroundColor: AppColors.text),
                    )
                  else
                    TextButton(
                      onPressed: () => context.push('/login'),
                      child: Text(l10n.signIn),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: () => context.push('/address-select'),
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 18, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(location, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: AppColors.muted, fontWeight: FontWeight.w500)),
                    ),
                    const SizedBox(width: 4),
                    if (selectedLocation.hasCoordinates)
                      Text(l10n.radiusKm(selectedLocation.radiusKm.toInt()), style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600)),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.muted),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(l10n.homeHeadline, style: const TextStyle(fontSize: 32, height: 1.15, fontWeight: FontWeight.w800, letterSpacing: -1.0, color: AppColors.text)),
              const SizedBox(height: 8),
              Text(l10n.homeSubheadline, style: const TextStyle(fontSize: 15, color: AppColors.muted, height: 1.4)),
              const SizedBox(height: 20),
              TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                onSubmitted: (v) => setState(() => _query = v.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: l10n.homeSearchHint,
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _search.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
              ),

              const SizedBox(height: 28),
              _SectionHeader(title: l10n.categories, action: l10n.seeAll, onAction: () => context.push('/categories')),
              const SizedBox(height: 14),
              categoriesAsync.when(
                loading: () => const _LoadingBlock(height: 180),
                error: (e, _) => _InlineRetry(message: friendlyApiError(e), onRetry: () => ref.invalidate(categoriesProvider)),
                data: (all) {
                  final roots = all.where((c) => c.parentId == null).toList();
                  final filtered = _query.isEmpty ? roots : roots.where((c) => c.localizedName(lang).toLowerCase().contains(_query) || c.name.toLowerCase().contains(_query)).toList();
                  if (filtered.isEmpty) return Text(l10n.categoriesNotFound, style: const TextStyle(color: AppColors.muted));
                  final shown = filtered.take(9).toList();
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: shown.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 16, crossAxisSpacing: 12, childAspectRatio: 0.78),
                    itemBuilder: (context, i) {
                      final c = shown[i];
                      return InkWell(
                        onTap: () => context.push('/category/${c.slug}', extra: c.localizedName(lang)),
                        borderRadius: BorderRadius.circular(14),
                        child: Column(children: [
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                              clipBehavior: Clip.antiAlias,
                              child: ServiceArtwork(assetPath: c.imageAsset, fit: BoxFit.cover, width: double.infinity, height: double.infinity, borderRadius: 16),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(height: 32, child: Text(c.localizedName(lang), maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, height: 1.25, color: AppColors.text))),
                        ]),
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 28),
              _PromoBanner(onTap: () => context.push('/categories')),
              const SizedBox(height: 28),
              _SectionHeader(title: l10n.popularServices, action: l10n.seeAll, onAction: () => context.push('/categories')),
              const SizedBox(height: 14),
              servicesAsync.when(
                loading: () => const _LoadingBlock(height: 210),
                error: (e, _) => _InlineRetry(message: friendlyApiError(e), onRetry: () => ref.invalidate(servicesProvider(null))),
                data: (all) {
                  final items = (_query.isEmpty ? all : all.where((s) => s.localizedName(lang).toLowerCase().contains(_query) || s.name.toLowerCase().contains(_query) || s.categoryName.toLowerCase().contains(_query)).toList()).take(10).toList();
                  if (items.isEmpty) return Text(l10n.servicesNotFound, style: const TextStyle(color: AppColors.muted));
                  return SizedBox(
                    height: 240,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 14),
                      itemBuilder: (context, i) {
                        final s = items[i];
                        return InkWell(
                          onTap: () => context.push('/service/${s.id}'),
                          borderRadius: BorderRadius.circular(16),
                          child: SizedBox(
                            width: 170,
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Container(
                                height: 140, width: double.infinity,
                                decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                                clipBehavior: Clip.antiAlias,
                                child: ServiceArtwork(assetPath: s.imageAsset, width: 170, height: 140, fit: BoxFit.cover, borderRadius: 16),
                              ),
                              const SizedBox(height: 10),
                              Text(s.localizedName(lang), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.3)),
                              const SizedBox(height: 4),
                              Text(s.pricingType == 'fixed' && s.basePrice > 0 ? l10n.priceFrom(formatPrice(s.basePrice)) : l10n.priceOnRequest, style: const TextStyle(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w700)),
                            ]),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),

              const SizedBox(height: 28),
              _SectionHeader(
                title: selectedLocation.hasCoordinates ? l10n.prosNearby : l10n.prosInCity,
                action: l10n.seeAll,
                onAction: () => ref.read(shellTabProvider.notifier).state = ShellTab.search,
              ),
              const SizedBox(height: 14),
              providersAsync.when(
                loading: () => const _LoadingBlock(height: 120),
                error: (e, _) => _InlineRetry(message: friendlyApiError(e), onRetry: () => ref.invalidate(providersListProvider(ProviderQuery(providerParams)))),
                data: (all) {
                  final items = (_query.isEmpty ? all : all.where((p) => p.displayName.toLowerCase().contains(_query) || p.city.toLowerCase().contains(_query)).toList()).take(5).toList();
                  if (items.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l10n.prosEmptyTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        Text(selectedLocation.hasCoordinates ? l10n.prosEmptyNearbyHint : l10n.prosEmptyCityHint, style: const TextStyle(color: AppColors.muted, height: 1.4)),
                        const SizedBox(height: 8),
                        TextButton(onPressed: () => context.push('/address-select'), child: Text(l10n.changeLocation)),
                      ]),
                    );
                  }
                  return Column(children: items.map((p) => _ProviderRow(provider: p, onTap: () => context.push('/provider/${p.id}'))).toList());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String action;
  final VoidCallback onAction;
  const _SectionHeader({required this.title, required this.action, required this.onAction});
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3))),
      TextButton(onPressed: onAction, child: Text(action)),
    ]);
  }
}

class _PromoBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _PromoBanner({required this.onTap});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        // Grows with the text: Kazakh and English lines run longer than
        // Russian, and large system fonts must not clip the button.
        constraints: const BoxConstraints(minHeight: 170),
        decoration: BoxDecoration(color: AppColors.softGreen, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(builder: (context, constraints) {
          final imageWidth = constraints.maxWidth * 5 / 11;
          return Stack(children: [
            Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              width: imageWidth,
              child: Image.asset('assets/images/services/banners/home_renovation.jpg', fit: BoxFit.cover, errorBuilder: (_, _, _) => Container(color: AppColors.softGreen, child: const Icon(Icons.home_work_outlined, size: 56, color: AppColors.secondary))),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20, 20, imageWidth + 16, 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Text(context.l10n.promoBadge, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary))),
                const SizedBox(height: 12),
                Text(context.l10n.promoTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.2, color: AppColors.text, letterSpacing: -0.3)),
                const SizedBox(height: 12),
                Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9), decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)), child: Text(context.l10n.findService, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13))),
              ]),
            ),
          ]);
        }),
      ),
    );
  }
}

class _ProviderRow extends StatelessWidget {
  final ProviderProfile provider;
  final VoidCallback onTap;
  const _ProviderRow({required this.provider, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = provider;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.softGreen,
              backgroundImage: (p.avatar != null && p.avatar!.isNotEmpty) ? NetworkImage(p.avatar!) : null,
              child: (p.avatar == null || p.avatar!.isEmpty) ? Text(p.displayName.isNotEmpty ? p.displayName[0].toUpperCase() : 'Q', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 18)) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(child: Text(p.displayName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
                  if (p.isVerified) ...[const SizedBox(width: 4), const Icon(Icons.verified_rounded, size: 16, color: AppColors.primary)],
                ]),
                const SizedBox(height: 3),
                Text(p.services.isNotEmpty ? p.services.first.categoryName : (p.city.isNotEmpty ? p.city : context.l10n.roleProvider), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                const SizedBox(height: 6),
                Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.star_rounded, size: 15, color: Color(0xFFE3A008)), const SizedBox(width: 3), Text(p.ratingAvg.toStringAsFixed(1), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)), Text(' (${p.reviewsCount})', style: const TextStyle(fontSize: 12, color: AppColors.muted))]),
                  if (p.experienceYears > 0) Text(context.l10n.yearsExperience(p.experienceYears), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  if (p.distanceKm != null) Text(context.l10n.kmFromYou(p.distanceKm!.toStringAsFixed(p.distanceKm! < 10 ? 1 : 0)), style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600)),
                ]),
              ]),
            ),
            const SizedBox(width: 8),
            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: AppColors.softGreen, borderRadius: BorderRadius.circular(10)), child: Text(context.l10n.open, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 12))),
          ]),
        ),
      ),
    );
  }
}

class _LoadingBlock extends StatelessWidget {
  final double height;
  const _LoadingBlock({required this.height});
  @override
  Widget build(BuildContext context) => SizedBox(height: height, child: const Center(child: CircularProgressIndicator()));
}

class _InlineRetry extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _InlineRetry({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [Expanded(child: Text(message, style: const TextStyle(color: AppColors.muted))), TextButton(onPressed: onRetry, child: Text(context.l10n.retry))]),
    );
  }
}
