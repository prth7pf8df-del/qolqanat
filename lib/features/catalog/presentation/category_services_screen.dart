import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/service_artwork.dart';
import '../data/catalog_repository.dart';
import '../../providers/data/providers_repository.dart';
import '../../location/data/location_controller.dart';
import '../../../l10n/l10n.dart';

class CategoryServicesScreen extends ConsumerWidget {
  final String slug;
  final String name;
  const CategoryServicesScreen({
    super.key,
    required this.slug,
    required this.name,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).languageCode;
    final servicesAsync = ref.watch(servicesProvider(slug));
    final categoriesAsync = ref.watch(categoriesProvider);
    final l10n = context.l10n;
    final location = ref.watch(locationControllerProvider);
    final providerQuery = ProviderQuery({
      'category': slug,
      ...location.toProviderParams(),
    });
    final providersAsync = ref.watch(providersListProvider(providerQuery));
    final currentCategory = categoriesAsync.valueOrNull
        ?.where((category) => category.slug == slug)
        .toList();
    final categoryPhoto = currentCategory?.isNotEmpty == true
        ? currentCategory!.first.imageAsset
        : '';
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 170,
              child: ServiceArtwork(
                assetPath: categoryPhoto.isNotEmpty
                    ? categoryPhoto
                    : categoryArtwork(name: name, slug: slug, icon: ''),
                fit: (categoryPhoto.isNotEmpty ? categoryPhoto : categoryArtwork(name: name, slug: slug, icon: ''))
                        ?.toLowerCase()
                        .endsWith('.png') ==
                    true
                    ? BoxFit.contain
                    : BoxFit.cover,
                borderRadius: 16,
              ),
            ),
          ),
          const SizedBox(height: 18),
          categoriesAsync.when(
            data: (categories) {
              final currentCategories = categories.where((category) => category.slug == slug).toList();
              final current = currentCategories.isEmpty ? null : currentCategories.first;
              if (current == null) return const SizedBox.shrink();
              final children = categories.where((category) => category.parentId == current.id).toList();
              if (children.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionTitle(title: l10n.subcategories),
                  const SizedBox(height: 9),
                  SizedBox(
                    height: 120,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: children.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final child = children[index];
                        return CategoryCard(
                          title: child.localizedName(locale),
                          icon: Icons.home_repair_service_outlined,
                          imageAsset: child.imageAsset.isNotEmpty ? child.imageAsset : categoryArtwork(name: child.name, slug: child.slug, icon: child.icon),
                          iconAsset: child.iconAsset,
                          onTap: () => context.push('/category/${child.slug}?name=${Uri.encodeComponent(child.localizedName(locale))}'),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (error, _) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(l10n.subcategoriesError(friendlyApiError(error)), style: const TextStyle(color: AppColors.muted)),
            ),
          ),
          SectionTitle(title: l10n.services),
          const SizedBox(height: 8),
          servicesAsync.when(
            data: (services) => services.isEmpty
                ? EmptyView(
                    icon: Icons.home_repair_service_outlined,
                    title: l10n.servicesEmptyTitle,
                    subtitle: l10n.servicesEmptyCategory,
                  )
                : Column(
                    children: services
                        .map(
                          (s) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: ServiceCard(
                              title: s.localizedName(locale),
                              detail: s.localizedDescription(locale).isEmpty
                                  ? s.categoryName
                                  : s.localizedDescription(locale),
                              price: s.pricingType == 'fixed' && s.basePrice > 0
                                  ? l10n.priceFrom(formatPrice(s.basePrice))
                                  : l10n.priceOnRequest,
                              imageAsset: s.imageAsset.isNotEmpty
                                  ? s.imageAsset
                                  : (serviceArtwork(name: s.name, slug: s.slug) ?? s.iconAsset),
                              imageFit: (s.imageAsset.isNotEmpty
                                          ? s.imageAsset
                                          : (serviceArtwork(name: s.name, slug: s.slug) ?? s.iconAsset))
                                      .toLowerCase()
                                      .endsWith('.png')
                                  ? BoxFit.contain
                                  : BoxFit.cover,
                              onTap: () => context.push('/service/${s.id}'),
                            ),
                          ),
                        )
                        .toList(),
                  ),
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(
              message: friendlyApiError(e),
              onRetry: () => ref.invalidate(servicesProvider(slug)),
            ),
          ),
          const SizedBox(height: 16),
          SectionTitle(title: l10n.prosInCategory),
          const SizedBox(height: 8),
          providersAsync.when(
            data: (providers) => providers.isEmpty
                ? EmptyView(
                    icon: Icons.person_search_outlined,
                    title: l10n.prosEmptyTitle,
                    subtitle: l10n.prosEmptyCategory,
                  )
                : Column(
                    children: providers
                        .map(
                          (p) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: SpecialistCard(
                              name: p.displayName,
                              specialty: p.description.isEmpty
                                  ? l10n.homeServicesPro
                                  : p.description,
                              rating: p.reviewsCount > 0
                                  ? p.ratingAvg.toStringAsFixed(1)
                                  : l10n.noReviews,
                              location: p.city.isNotEmpty
                                  ? p.city
                                  : location.city.localizedName(l10n),
                              imageUrl: p.avatar,
                              onTap: () => context.push('/provider/${p.id}'),
                            ),
                          ),
                        )
                        .toList(),
                  ),
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(
              message: friendlyApiError(e),
              onRetry: () =>
                  ref.invalidate(providersListProvider(providerQuery)),
            ),
          ),
        ],
      ),
    );
  }
}
