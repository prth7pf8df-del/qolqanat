import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../data/catalog_repository.dart';
import '../../providers/data/providers_repository.dart';

class CategoryServicesScreen extends ConsumerWidget {
  final String slug; final String name;
  const CategoryServicesScreen({super.key, required this.slug, required this.name});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesAsync = ref.watch(servicesProvider(slug));
    final providersAsync = ref.watch(providersListProvider({'category': slug}));
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle(title: 'Услуги'),
          const SizedBox(height: 8),
          servicesAsync.when(
            data: (services) => services.isEmpty
                ? const EmptyView(icon: Icons.home_repair_service_outlined, title: 'Услуг пока нет')
                : Column(children: services.map((s) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(s.description.isEmpty ? s.categoryName : s.description),
                      trailing: Text(formatPrice(s.basePrice), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                    ),
                  )).toList()),
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(message: e.toString(), onRetry: () => ref.invalidate(servicesProvider(slug))),
          ),
          const SizedBox(height: 16),
          const SectionTitle(title: 'Специалисты в этой категории'),
          const SizedBox(height: 8),
          providersAsync.when(
            data: (providers) => providers.isEmpty
                ? const EmptyView(icon: Icons.person_search_outlined, title: 'Пока нет специалистов', subtitle: 'Специалисты появятся здесь, когда добавят эту услугу.')
                : Column(children: providers.map((p) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: CircleAvatar(backgroundColor: AppColors.primary.withValues(alpha: 0.1), child: Text(p.displayName.isNotEmpty ? p.displayName[0].toUpperCase() : 'S', style: const TextStyle(color: AppColors.primary))),
                      title: Text(p.displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('⭐ ${p.ratingAvg.toStringAsFixed(1)} • ${p.city.isNotEmpty ? p.city : "Кызылорда"}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/provider/${p.id}'),
                    ),
                  )).toList()),
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(message: e.toString(), onRetry: () => ref.invalidate(providersListProvider({'category': slug}))),
          ),
        ],
      ),
    );
  }
}
