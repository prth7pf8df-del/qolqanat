import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/service_artwork.dart';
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
  String? _sort;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Map<String, String?> get _providerParams => {
    'search': _query.isEmpty ? null : _query,
    'available': 'true',
    'ordering': _sort,
  };

  void _applySearch(String value) => setState(() => _query = value.trim());

  Future<void> _showFilters() async {
    final selection = await showModalBottomSheet<String?>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Сначала показывать',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              for (final option in [
                (null, 'Рекомендованные'),
                ('-rating_avg', 'С высоким рейтингом'),
              ])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(option.$2),
                  trailing: Icon(
                    _sort == option.$1
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: _sort == option.$1
                        ? AppColors.primary
                        : AppColors.muted,
                  ),
                  onTap: () => Navigator.pop(context, option.$1 ?? ''),
                ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, ''),
                  child: const Text('Сбросить'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (selection != null) {
      setState(() => _sort = selection.isEmpty ? null : selection);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final categoriesAsync = ref.watch(categoriesProvider);
    final providerQuery = ProviderQuery(_providerParams);
    final providersAsync = ref.watch(providersListProvider(providerQuery));
    final firstName = user?.firstName.trim().isNotEmpty == true
        ? user!.firstName.trim()
        : 'добро пожаловать';

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(categoriesProvider);
            ref.invalidate(providersListProvider(providerQuery));
          },
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 30),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            'assets/images/app_icon_1024.png',
                            width: 34,
                            height: 34,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'qolqanat',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Уведомления',
                    onPressed: () => context.push('/notifications'),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.text,
                    ),
                    icon: const Icon(Icons.notifications_none_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 17,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      user?.customerProfile?.defaultAddress.isNotEmpty == true
                          ? user!.customerProfile!.defaultAddress
                          : (user?.customerProfile?.city.isNotEmpty == true
                                ? user!.customerProfile!.city
                                : 'Адрес оказания услуги'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                'Здравствуйте, $firstName',
                style: const TextStyle(color: AppColors.muted, fontSize: 14),
              ),
              const SizedBox(height: 7),
              const Text(
                'Дом в порядке.\nДень тоже.',
                style: TextStyle(
                  fontSize: 31,
                  fontWeight: FontWeight.w800,
                  height: 1.08,
                  letterSpacing: -1.1,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Проверенные специалисты для ваших дел',
                style: TextStyle(fontSize: 14, color: AppColors.muted),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _search,
                      textInputAction: TextInputAction.search,
                      onSubmitted: _applySearch,
                      onChanged: (value) {
                        if (value.isEmpty && _query.isNotEmpty) {
                          _applySearch('');
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'Что нужно сделать?',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.primary,
                        ),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () {
                                  _search.clear();
                                  _applySearch('');
                                },
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  IconButton.filled(
                    onPressed: _showFilters,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(52, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.tune_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              Row(
                children: [
                  const Expanded(child: SectionTitle(title: 'Что нужно дому?')),
                  if (_query.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        _search.clear();
                        _applySearch('');
                      },
                      child: const Text('Сбросить'),
                    ),
                ],
              ),
              const SizedBox(height: 9),
              categoriesAsync.when(
                data: (allCategories) {
                  final categories = allCategories
                      .where((category) => category.parentId == null)
                      .toList();
                  return categories.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          'Категории появятся здесь, когда каталог будет доступен.',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 13,
                          ),
                        ),
                      )
                    : SizedBox(
                        height: 120,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: categories.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final category = categories[index];
                            final locale = Localizations.localeOf(context).languageCode;
                            return CategoryCard(
                              title: category.localizedName(locale),
                              icon: _iconFor(category.icon),
                              imageAsset: category.imageAsset.isNotEmpty
                                  ? category.imageAsset
                                  : categoryArtwork(name: category.name, slug: category.slug, icon: category.icon),
                              iconAsset: category.iconAsset,
                              onTap: () => context.push(
                                '/category/${category.slug}?name=${Uri.encodeComponent(category.localizedName(locale))}',
                              ),
                            );
                          },
                        ),
                      );
                },
                loading: () =>
                    const SizedBox(height: 108, child: LoadingView()),
                error: (e, _) => _InlineRetry(
                  message: 'Не удалось загрузить категории',
                  onTap: () => ref.invalidate(categoriesProvider),
                ),
              ),
              const SizedBox(height: 26),
              _HomePromotion(onTap: () => context.go('/home')),
              const SizedBox(height: 27),
              SectionTitle(
                title: _query.isEmpty
                    ? 'Специалисты рядом'
                    : 'Результаты поиска',
                actionText: 'Все',
                onAction: () => context.go('/home'),
              ),
              const SizedBox(height: 4),
              providersAsync.when(
                data: (providers) {
                  if (providers.isEmpty) {
                    return const EmptyView(
                      icon: Icons.person_search_outlined,
                      title: 'Специалисты не найдены',
                      subtitle:
                          'Попробуйте другой запрос или выберите категорию.',
                    );
                  }
                  return Column(
                    children: providers
                        .map((provider) => _ProviderRow(provider: provider))
                        .toList(),
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: LoadingView(),
                ),
                error: (e, _) => _InlineRetry(
                  message: friendlyApiError(e),
                  onTap: () =>
                      ref.invalidate(providersListProvider(providerQuery)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(String name) => switch (name) {
    'cleaning_services' => Icons.cleaning_services_outlined,
    'electrical_services' => Icons.electrical_services_outlined,
    'plumbing' => Icons.plumbing_outlined,
    'handyman' => Icons.handyman_outlined,
    'chair' => Icons.chair_outlined,
    'build' => Icons.build_outlined,
    _ => Icons.home_repair_service_outlined,
  };
}

class _HomePromotion extends StatelessWidget {
  const _HomePromotion({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: SizedBox(
      height: 166,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/services/banners/home_renovation.jpg',
            fit: BoxFit.cover,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xCC17231D), Color(0x0017231D)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text(
                  'Дом, в котором\nприятно жить',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 21,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 9),
                TextButton(
                  onPressed: onTap,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.zero,
                  ),
                  child: const Text('Найти мастера  →'),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _ProviderRow extends StatelessWidget {
  const _ProviderRow({required this.provider});
  final dynamic provider;
  @override
  Widget build(BuildContext context) {
    final p = provider;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SpecialistCard(
        name: p.displayName,
        specialty: p.description.isNotEmpty
            ? p.description
            : 'Специалист по дому',
        rating: p.reviewsCount > 0
            ? p.ratingAvg.toStringAsFixed(1)
            : 'Нет отзывов',
        location: p.city.isNotEmpty ? p.city : 'Кызылорда',
        imageUrl: p.avatar,
        onTap: () => context.push('/provider/${p.id}'),
      ),
    );
  }
}

class _InlineRetry extends StatelessWidget {
  const _InlineRetry({required this.message, required this.onTap});
  final String message;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 15),
    child: Row(
      children: [
        Expanded(
          child: Text(message, style: const TextStyle(color: AppColors.muted)),
        ),
        TextButton(onPressed: onTap, child: const Text('Повторить')),
      ],
    ),
  );
}
