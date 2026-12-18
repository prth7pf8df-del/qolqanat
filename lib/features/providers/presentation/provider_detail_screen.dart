import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../data/providers_repository.dart';
import '../../reviews/data/reviews_repository.dart';

class ProviderDetailScreen extends ConsumerWidget {
  final int providerId;
  const ProviderDetailScreen({super.key, required this.providerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providerAsync = ref.watch(providerDetailProvider(providerId));
    final reviewsAsync = ref.watch(providerReviewsProvider(providerId));

    return Scaffold(
      appBar: AppBar(title: const Text('Специалист')),
      body: providerAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(
          message: friendlyMessage(error),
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
                    backgroundColor: AppColors.primary.withValues(alpha: 0.10),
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
                            Flexible(
                              child: Text(
                                p.displayName,
                                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.15, letterSpacing: -0.4),
                              ),
                            ),
                            if (p.isVerified) ...[
                              const SizedBox(width: 6),
                              const Icon(Icons.verified_rounded, size: 18, color: AppColors.primary),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          p.services.isNotEmpty ? p.services.first.categoryName : 'Специалист Qolqanat',
                          style: const TextStyle(color: AppColors.muted, fontSize: 14),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (p.reviewsCount > 0)
                              _Meta(icon: Icons.star_rounded, iconColor: AppColors.accent, text: '${p.ratingAvg.toStringAsFixed(1)} (${p.reviewsCount} отзывов)')
                            else
                              const _Meta(text: 'Пока нет отзывов'),
                            _Meta(icon: Icons.work_outline_rounded, text: '${p.experienceYears} лет опыта'),
                            _Meta(icon: Icons.location_on_outlined, text: p.city.isNotEmpty ? p.city : 'Кызылорда'),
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
              const _SectionLabel(title: 'Услуги и цены'),
              const SizedBox(height: 6),
              if (!hasServices)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text('Специалист пока не добавил услуги.', style: TextStyle(color: AppColors.muted)),
                )
              else
                ...p.services.map((s) => InkWell(
                      onTap: p.isAvailable ? () => context.push('/create-order?providerId=${p.id}&serviceId=${s.serviceId}') : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.serviceName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 3),
                                  Text(s.description.isNotEmpty ? s.description : (s.priceUnit.isNotEmpty ? s.priceUnit : s.categoryName), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                                  if (s.experienceYears != null)
                                    Text('Опыт по услуге: ${s.experienceYears} лет', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              s.pricingType == 'fixed' && s.price > 0 ? formatPrice(s.price) : 'Цена договорная',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primary),
                            ),
                          ],
                        ),
                      ),
                    )),
              const SizedBox(height: 28),
              const _SectionLabel(title: 'Портфолио'),
              const SizedBox(height: 8),
              if (p.portfolio.isEmpty)
                const Text('Фотографии работ пока не добавлены.', style: TextStyle(color: AppColors.muted))
              else
                SizedBox(
                  height: 208,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: p.portfolio.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final item = p.portfolio[index];
                      return SizedBox(
                        width: 230,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.network(
                              item['image']?.toString() ?? '',
                              width: 230,
                              height: 158,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                width: 230,
                                height: 158,
                                color: AppColors.surfaceMuted,
                                child: const Icon(Icons.image_not_supported_outlined),
                              ),
                            ),
                          ),
                          if ((item['caption'] ?? '').toString().isNotEmpty) ...[
                            const SizedBox(height: 5),
                            Text(item['caption'].toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.inkSoft)),
                          ],
                        ]),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 28),
              const _SectionLabel(title: 'Отзывы'),
              const SizedBox(height: 4),
              reviewsAsync.when(
                loading: () => const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: LoadingView()),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(children: [
                    Expanded(child: Text('Не удалось загрузить отзывы.', style: TextStyle(color: AppColors.muted))),
                    TextButton(onPressed: () => ref.invalidate(providerReviewsProvider(providerId)), child: const Text('Повторить')),
                  ]),
                ),
                data: (reviews) {
                  if (reviews.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Text('Пока нет отзывов.', style: TextStyle(color: AppColors.muted)),
                    );
                  }
                  return Column(
                    children: reviews.take(5).map((r) => Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(r.customerName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))),
                              _Stars(rating: r.rating),
                            ],
                          ),
                          if (r.text.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(r.text, style: const TextStyle(color: AppColors.inkSoft, height: 1.45, fontSize: 14)),
                          ],
                        ],
                      ),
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
                    onPressed: p.isAvailable ? () => context.push('/create-order?providerId=${p.id}&serviceId=${p.services.first.serviceId}') : null,
                    child: Text(p.isAvailable ? 'Заказать услугу' : 'Сейчас не принимает'),
                  ),
                ),
              ),
        orElse: () => null,
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final IconData? icon;
  final String text;
  final Color? iconColor;
  const _Meta({this.icon, required this.text, this.iconColor});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: iconColor ?? AppColors.muted),
          const SizedBox(width: 4),
        ],
        Text(text, style: const TextStyle(fontSize: 13, color: AppColors.inkSoft)),
      ],
    );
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
        child: Text(available ? 'Принимает заказы' : 'Временно недоступен', style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) => Icon(i < rating ? Icons.star_rounded : Icons.star_border_rounded, size: 15, color: AppColors.accent)),
    );
  }
}

String friendlyMessage(Object error) => friendlyApiError(error);
