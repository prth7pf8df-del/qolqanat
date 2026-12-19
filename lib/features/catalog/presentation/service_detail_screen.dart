import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/service_artwork.dart';
import '../../providers/data/providers_repository.dart';
import '../../location/data/location_controller.dart';
import '../data/catalog_repository.dart';
import '../../../l10n/l10n.dart';

class ServiceDetailScreen extends ConsumerWidget {
  const ServiceDetailScreen({super.key, required this.serviceId});

  final int serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serviceAsync = ref.watch(serviceDetailProvider(serviceId));
    final l10n = context.l10n;
    final location = ref.watch(locationControllerProvider);
    final query = ProviderQuery({
      'service': '$serviceId',
      ...location.toProviderParams(),
    });
    final providersAsync = ref.watch(providersListProvider(query));

    return Scaffold(
      body: serviceAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => Scaffold(
          appBar: AppBar(),
          body: ErrorView(
            message: friendlyApiError(error),
            onRetry: () => ref.invalidate(serviceDetailProvider(serviceId)),
          ),
        ),
        data: (service) {
          final locale = Localizations.localeOf(context).languageCode;
          final serviceName = service.localizedName(locale);
          final serviceDescription = service.localizedDescription(locale);
          // The service's own category, translated, shown above the title
          // unless it would just repeat it.
          final categoryLabel =
              ref
                  .watch(categoriesProvider)
                  .valueOrNull
                  ?.where((c) => c.id == service.categoryId)
                  .firstOrNull
                  ?.localizedName(locale) ??
              service.categoryName;
          final artwork = (service.imageAsset.isNotEmpty ? service.imageAsset : null) ??
              serviceArtwork(name: service.name, slug: service.slug) ??
              (service.iconAsset.isNotEmpty ? service.iconAsset : null) ??
              categoryArtwork(
                name: service.categoryName,
                slug: service.categorySlug,
                icon: '',
              );
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 280,
                title: Text(serviceName, maxLines: 1, overflow: TextOverflow.ellipsis),
                flexibleSpace: FlexibleSpaceBar(
                  background: Padding(
                    padding: const EdgeInsets.only(top: 92),
                    child: ServiceArtwork(
                      assetPath: artwork,
                      width: double.infinity,
                      height: double.infinity,
                      // Service artwork is photography (jpg or png):
                      // fill the header edge to edge.
                      fit: artwork?.toLowerCase().endsWith('.svg') == true
                          ? BoxFit.contain
                          : BoxFit.cover,
                      borderRadius: 0,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
                sliver: SliverList.list(
                  children: [
                    if (categoryLabel.isNotEmpty &&
                        categoryLabel.toLowerCase() !=
                            serviceName.toLowerCase()) ...[
                      Text(
                        categoryLabel,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 7),
                    ],
                    Text(
                      serviceName,
                      style: const TextStyle(
                        fontSize: 27,
                        height: 1.12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    if (service.pricingType == 'fixed' && service.basePrice > 0) ...[
                      const SizedBox(height: 12),
                      Text(
                        '${l10n.priceFrom(formatPrice(service.basePrice))} ${priceUnitLabel(l10n, service.priceUnit)}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    SectionTitle(title: l10n.aboutService),
                    const SizedBox(height: 8),
                    Text(
                      serviceDescription.trim().isEmpty
                          ? l10n.serviceNoDescription
                          : serviceDescription,
                      style: const TextStyle(
                        color: AppColors.inkSoft,
                        height: 1.55,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SectionTitle(title: l10n.prosForService),
                    const SizedBox(height: 10),
                    providersAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.all(20),
                        child: LoadingView(),
                      ),
                      error: (error, _) => ErrorView(
                        message: friendlyApiError(error),
                        onRetry: () => ref.invalidate(providersListProvider(query)),
                      ),
                      data: (providers) {
                        final matching = providers.where((provider) =>
                            provider.services.any((item) =>
                                item.serviceId == serviceId && item.isActive));
                        if (matching.isEmpty) {
                          return EmptyView(
                            icon: Icons.person_search_outlined,
                            title: l10n.prosEmptyTitle,
                            subtitle: l10n.prosEmptyService,
                          );
                        }
                        return Column(
                          children: [
                            for (final provider in matching)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: SpecialistCard(
                                  name: provider.displayName,
                                  specialty: provider.description.isNotEmpty
                                      ? provider.description
                                      : serviceName,
                                  rating: provider.reviewsCount > 0
                                      ? provider.ratingAvg.toStringAsFixed(1)
                                      : l10n.noReviews,
                                  location: provider.city.isNotEmpty ? provider.city : location.city.localizedName(l10n),
                                  imageUrl: provider.avatar,
                                  onTap: () => context.push('/provider/${provider.id}'),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.servicePriceDisclaimer,
                      style: const TextStyle(color: AppColors.muted, fontSize: 12, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
