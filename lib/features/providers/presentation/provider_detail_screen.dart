import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
        error: (e, _) => ErrorView(message: e.toString(), onRetry: () => ref.invalidate(providerDetailProvider(providerId))),
        data: (p) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(children: [
              CircleAvatar(radius: 36, backgroundColor: AppColors.primary.withValues(alpha: 0.1), child: Text(p.displayName.isNotEmpty ? p.displayName[0].toUpperCase() : 'S', style: const TextStyle(fontSize: 28, color: AppColors.primary, fontWeight: FontWeight.w700))),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.displayName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.star_rounded, color: AppColors.accent, size: 18),
                  const SizedBox(width: 4),
                  Text('${p.ratingAvg.toStringAsFixed(1)} (${p.reviewsCount} отзывов)', style: const TextStyle(color: AppColors.muted)),
                ]),
                const SizedBox(height: 4),
                Text(p.city.isNotEmpty ? p.city : 'Кызылорда', style: const TextStyle(color: AppColors.muted)),
              ])),
            ]),
            const SizedBox(height: 16),
            if (p.description.isNotEmpty) ...[
              const Text('О специалисте', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 6),
              Text(p.description, style: const TextStyle(color: AppColors.text, height: 1.4)),
              const SizedBox(height: 16),
            ],
            Wrap(spacing: 8, runSpacing: 8, children: [
              _InfoPill(icon: Icons.work_outline, text: '${p.experienceYears} лет опыта'),
              _InfoPill(icon: Icons.check_circle_outline, text: '${p.completedOrdersCount} заказов'),
              _InfoPill(icon: p.isAvailable ? Icons.circle : Icons.circle_outlined, text: p.isAvailable ? 'Доступен' : 'Занят', color: p.isAvailable ? AppColors.success : AppColors.muted),
            ]),
            const SizedBox(height: 20),
            const Text('Услуги и цены', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 8),
            if (p.services.isEmpty)
              const Text('Специалист пока не добавил услуги.', style: TextStyle(color: AppColors.muted))
            else
              ...p.services.map((s) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(s.serviceName, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(s.categoryName),
                  trailing: Text(formatPrice(s.price), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                  onTap: () => context.push('/create-order?providerId=${p.id}&serviceId=${s.serviceId}'),
                ),
              )),
            const SizedBox(height: 16),
            const Text('Отзывы', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 8),
            reviewsAsync.when(
              data: (reviews) => reviews.isEmpty
                  ? const Text('Отзывов пока нет.', style: TextStyle(color: AppColors.muted))
                  : Column(children: reviews.take(5).map((r) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Expanded(child: Text(r.customerName, style: const TextStyle(fontWeight: FontWeight.w600))),
                            Row(children: List.generate(5, (i) => Icon(i < r.rating ? Icons.star_rounded : Icons.star_border_rounded, size: 16, color: AppColors.accent))),
                          ]),
                          if (r.text.isNotEmpty) ...[const SizedBox(height: 6), Text(r.text, style: const TextStyle(color: AppColors.muted))],
                        ]),
                      ),
                    )).toList()),
              loading: () => const LoadingView(),
              error: (e, _) => Text('Не удалось загрузить отзывы: $e'),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
      bottomNavigationBar: providerAsync.maybeWhen(
        data: (p) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: ElevatedButton(
              onPressed: p.services.isEmpty ? null : () {
                // pick first service by default
                final s = p.services.first;
                context.push('/create-order?providerId=${p.id}&serviceId=${s.serviceId}');
              },
              child: const Text('Заказать услугу'),
            ),
          ),
        ),
        orElse: () => null,
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon; final String text; final Color? color;
  const _InfoPill({required this.icon, required this.text, this.color});
  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.muted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 14, color: c), const SizedBox(width: 6), Text(text, style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w600))]),
    );
  }
}
