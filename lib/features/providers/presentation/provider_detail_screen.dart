import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/location/cities.dart';
import '../../auth/data/auth_controller.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/network/api_client.dart';
import '../data/providers_repository.dart';
import '../../reviews/data/reviews_repository.dart';
import '../../../l10n/l10n.dart';

class ProviderDetailScreen extends ConsumerWidget {
  final int providerId;
  const ProviderDetailScreen({super.key, required this.providerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providerAsync = ref.watch(providerDetailProvider(providerId));
    final reviewsAsync = ref.watch(providerReviewsProvider(providerId));

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.roleProvider)),
      body: providerAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(
          message: friendlyApiError(error),
          onRetry: () => ref.invalidate(providerDetailProvider(providerId)),
        ),
        data: (p) {
          final hasServices = p.services.isNotEmpty;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: AppColors.softGreen,
                    backgroundImage: (p.avatar != null && p.avatar!.isNotEmpty) ? NetworkImage(p.avatar!) : null,
                    child: (p.avatar == null || p.avatar!.isEmpty)
                        ? Text(
                            p.displayName.isNotEmpty ? p.displayName[0].toUpperCase() : 'Q',
                            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.primary),
                          )
                        : null,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(child: Text(p.displayName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.15, letterSpacing: -0.4))),
                            if (p.isVerified) ...[
                              const SizedBox(width: 6),
                              const Icon(Icons.verified_rounded, size: 18, color: AppColors.primary),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          p.services.isNotEmpty ? p.services.first.categoryName : context.l10n.qolqanatPro,
                          style: const TextStyle(color: AppColors.muted, fontSize: 14),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _Meta(icon: Icons.star_rounded, iconColor: const Color(0xFFE3A008), text: '${p.ratingAvg.toStringAsFixed(1)} · ${context.l10n.reviewsCount(p.reviewsCount)}'),
                            if (p.experienceYears > 0) _Meta(icon: Icons.work_outline_rounded, text: context.l10n.yearsExperience(p.experienceYears)),
                            _Meta(icon: Icons.location_on_outlined, text: p.city.isNotEmpty ? (cityFromApiName(p.city)?.localizedName(context.l10n) ?? p.city) : context.l10n.cityNotSpecified),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _AvailabilityPill(available: p.isAvailable),
              if (p.description.isNotEmpty) ...[
                const SizedBox(height: 22),
                Text(p.description, style: const TextStyle(fontSize: 15, height: 1.55, color: AppColors.inkSoft)),
              ],
              const SizedBox(height: 28),
              _SectionLabel(title: context.l10n.servicesAndPrices),
              const SizedBox(height: 6),
              if (!hasServices)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(context.l10n.providerNoServices, style: const TextStyle(color: AppColors.muted)),
                )
              else
                ...p.services.map((s) => InkWell(
                      onTap: () => context.push('/create-order?providerId=${p.id}&serviceId=${s.serviceId}'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(s.serviceName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 3),
                                Text(s.priceUnit.isNotEmpty ? s.priceUnit : s.categoryName, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                              ]),
                            ),
                            const SizedBox(width: 12),
                            Text(formatPrice(s.price), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primary)),
                          ],
                        ),
                      ),
                    )),
              const SizedBox(height: 28),
              _SectionLabel(title: context.l10n.reviews),
              const SizedBox(height: 4),
              reviewsAsync.when(
                loading: () => const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: LoadingView()),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(children: [
                    Expanded(child: Text(context.l10n.reviewsLoadError, style: const TextStyle(color: AppColors.muted))),
                    TextButton(onPressed: () => ref.invalidate(providerReviewsProvider(providerId)), child: Text(context.l10n.retry)),
                  ]),
                ),
                data: (reviews) {
                  if (reviews.isEmpty) {
                    return Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Text(context.l10n.reviewsEmpty, style: const TextStyle(color: AppColors.muted)));
                  }
                  return Column(
                    children: reviews.take(5).map((r) => Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(r.customerName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))),
                          _Stars(rating: r.rating),
                        ]),
                        if (r.text.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(r.text, style: const TextStyle(color: AppColors.inkSoft, height: 1.45, fontSize: 14)),
                        ],
                      ]),
                    )).toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: providerAsync.maybeWhen(
        data: (p) => p.services.isEmpty
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                  child: ElevatedButton(
                    onPressed: () => context.push('/create-order?providerId=${p.id}&serviceId=${p.services.first.serviceId}'),
                    child: Text(ref.watch(authControllerProvider.select((s) => s.isAuthenticated)) ? context.l10n.orderService : context.l10n.signInToOrder),
                  ),
                ),
              ),
        orElse: () => null,
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? iconColor;
  const _Meta({required this.icon, required this.text, this.iconColor});
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 16, color: iconColor ?? AppColors.muted),
      const SizedBox(width: 4),
      Text(text, style: const TextStyle(fontSize: 13, color: AppColors.inkSoft)),
    ]);
  }
}

class _AvailabilityPill extends StatelessWidget {
  final bool available;
  const _AvailabilityPill({required this.available});
  @override
  Widget build(BuildContext context) {
    final color = available ? AppColors.success : AppColors.muted;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(20)),
        child: Text(available ? context.l10n.acceptingOrders : context.l10n.temporarilyUnavailable, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;
  const _SectionLabel({required this.title});
  @override
  Widget build(BuildContext context) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.2));
  }
}

class _Stars extends StatelessWidget {
  final int rating;
  const _Stars({required this.rating});
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: List.generate(5, (i) => Icon(i < rating ? Icons.star_rounded : Icons.star_border_rounded, size: 15, color: const Color(0xFFE3A008))));
  }
}
