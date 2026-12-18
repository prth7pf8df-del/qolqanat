import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/service_artwork.dart';
import '../../providers/data/providers_repository.dart';
import '../data/catalog_repository.dart';

class ServiceDetailScreen extends ConsumerWidget {
  const ServiceDetailScreen({super.key, required this.serviceId});

  final int serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serviceAsync = ref.watch(serviceDetailProvider(serviceId));
    final query = ProviderQuery({'service': '$serviceId'});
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
                      fit: artwork?.toLowerCase().endsWith('.png') == true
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
                    Text(
                      service.categoryName,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 7),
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
                        '?? ${formatPrice(service.basePrice)} ${service.priceUnit}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    const SectionTitle(title: '?? ??????'),
                    const SizedBox(height: 8),
                    Text(
                      serviceDescription.trim().isEmpty
                          ? '???????? ?????? ???????? ????? ?????????? ????????????.'
                          : serviceDescription,
                      style: const TextStyle(
                        color: AppColors.inkSoft,
                        height: 1.55,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const SectionTitle(title: '??????????? ?? ???? ??????'),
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
                          return const EmptyView(
                            icon: Icons.person_search_outlined,
                            title: '???????????? ???? ???',
                            subtitle: '????? ?????????????? ?????????? ??????? ??? ??????, ??? ????? ????? ??????? ?????.',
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
                                      : '??? ???????',
                                  location: provider.city.isNotEmpty ? provider.city : '?????????',
                                  imageUrl: provider.avatar,
                                  onTap: () => context.push('/provider/${provider.id}'),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '?????? ? ??????? ???????????? ? ??????? ???????????. ???? ????? ??? ??????????? ???????????, ?????????? ???????? ????? ??? ?????????.',
                      style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.4),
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
