import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../auth/data/auth_controller.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../providers/data/providers_repository.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() { _search.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final categoriesAsync = ref.watch(categoriesProvider);
    final providersAsync = ref.watch(providersListProvider({'search': _query.isEmpty ? null : _query, 'available': 'true'}));

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(categoriesProvider);
            ref.invalidate(providersListProvider({'search': _query.isEmpty ? null : _query, 'available': 'true'}));
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Привет, ${user?.firstName.isNotEmpty == true ? user!.firstName : 'гость'} 👋', style: const TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 4),
                  const Text('Найдите надёжного\nспециалиста рядом', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, height: 1.2)),
                ])),
                IconButton(
                  onPressed: () => context.push('/notifications'),
                  icon: const Icon(Icons.notifications_none_rounded),
                )
              ]),
              const SizedBox(height: 18),
              TextField(
                controller: _search,
                decoration: InputDecoration(
                  hintText: 'Поиск услуги или специалиста...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isNotEmpty ? IconButton(icon: const Icon(Icons.close), onPressed: () { _search.clear(); setState(() => _query=''); }) : null,
                ),
                onSubmitted: (v) => setState(() => _query = v.trim()),
                onChanged: (v) { if (v.isEmpty && _query.isNotEmpty) setState(() => _query=''); },
              ),
              const SizedBox(height: 22),
              const SectionTitle(title: 'Категории услуг'),
              const SizedBox(height: 10),
              categoriesAsync.when(
                data: (cats) => SizedBox(
                  height: 108,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: cats.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, i) {
                      final c = cats[i];
                      return InkWell(
                        onTap: () => context.push('/category/${c.slug}?name=${Uri.encodeComponent(c.name)}'),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: 96,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Container(
                              width: 42, height: 42,
                              decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                              child: Icon(_iconFor(c.icon), color: AppColors.primary),
                            ),
                            const SizedBox(height: 8),
                            Text(c.name, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          ]),
                        ),
                      );
                    },
                  ),
                ),
                loading: () => const SizedBox(height: 100, child: LoadingView()),
                error: (e, _) => ErrorView(message: e.toString(), onRetry: () => ref.invalidate(categoriesProvider)),
              ),
              const SizedBox(height: 22),
              SectionTitle(title: _query.isEmpty ? 'Рекомендуемые специалисты' : 'Результаты поиска', actionText: _query.isEmpty ? null : 'Сбросить', onAction: () { _search.clear(); setState(() => _query=''); }),
              const SizedBox(height: 10),
              providersAsync.when(
                data: (providers) {
                  if (providers.isEmpty) {
                    return const EmptyView(icon: Icons.person_search_outlined, title: 'Специалисты не найдены', subtitle: 'Попробуйте изменить запрос или выберите другую категорию.');
                  }
                  return Column(children: providers.map((p) => _ProviderCard(provider: p)).toList());
                },
                loading: () => const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
                error: (e, _) => ErrorView(message: e.toString(), onRetry: () => ref.invalidate(providersListProvider({'search': _query.isEmpty ? null : _query, 'available': 'true'}))),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(String name) {
    switch (name) {
      case 'cleaning_services': return Icons.cleaning_services_outlined;
      case 'electrical_services': return Icons.electrical_services_outlined;
      case 'plumbing': return Icons.plumbing_outlined;
      case 'handyman': return Icons.handyman_outlined;
      case 'chair': return Icons.chair_outlined;
      case 'build': return Icons.build_outlined;
      default: return Icons.home_repair_service_outlined;
    }
  }
}

class _ProviderCard extends StatelessWidget {
  final dynamic provider; // ProviderProfile
  const _ProviderCard({required this.provider});
  @override
  Widget build(BuildContext context) {
    final p = provider;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/provider/${p.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              child: Text((p.displayName.isNotEmpty ? p.displayName[0] : 'S').toUpperCase(), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 20)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(p.displayName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
                if (p.isAvailable)
                  Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: const Text('Доступен', style: TextStyle(color: AppColors.success, fontSize: 11, fontWeight: FontWeight.w600))),
              ]),
              const SizedBox(height: 4),
              Text(p.description.isNotEmpty ? p.description : 'Специалист Qolqanat', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.star_rounded, size: 16, color: AppColors.accent),
                const SizedBox(width: 4),
                Text(p.ratingAvg.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                Text(' (${p.reviewsCount})', style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                const SizedBox(width: 10),
                const Icon(Icons.location_on_outlined, size: 15, color: AppColors.muted),
                const SizedBox(width: 2),
                Expanded(child: Text(p.city.isNotEmpty ? p.city : 'Кызылорда', style: const TextStyle(color: AppColors.muted, fontSize: 13), overflow: TextOverflow.ellipsis)),
              ]),
            ])),
          ]),
        ),
      ),
    );
  }
}
