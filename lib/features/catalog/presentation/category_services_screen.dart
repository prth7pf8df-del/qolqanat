import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/media/photos.dart';
import '../../../core/network/api_client.dart';
import '../../../ds/components.dart';
import '../../../ds/marketplace.dart';
import '../../../ds/photo_header.dart';
import '../../../ds/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../location/data/location_controller.dart';
import '../../providers/data/providers_repository.dart';
import '../data/catalog_repository.dart';

const _c = QColors.light;

class CategoryServicesScreen extends ConsumerWidget {
  final String slug;
  final String name;
  const CategoryServicesScreen({super.key, required this.slug, required this.name});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = Localizations.localeOf(context).languageCode;
    final l10n = context.l10n;
    final servicesAsync = ref.watch(servicesProvider(slug));
    final categoriesAsync = ref.watch(categoriesProvider);
    final location = ref.watch(locationControllerProvider);
    final providerQuery = ProviderQuery({'category': slug, ...location.toProviderParams()});
    final providersAsync = ref.watch(providersListProvider(providerQuery));

    final categories = categoriesAsync.valueOrNull ?? const <CategoryModel>[];
    final current = categories.where((c) => c.slug == slug).firstOrNull;
    final children = current == null
        ? const <CategoryModel>[]
        : categories.where((c) => c.parentId == current.id).toList();
    final title = current?.localizedName(lang) ?? name;
    final photo = current != null ? categoryPhoto(current) : Photos.forText([slug, name]);
    final description = current?.localizedDescription(lang) ?? '';

    return Scaffold(
      backgroundColor: _c.surface50,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(servicesProvider(slug));
          ref.invalidate(providersListProvider(providerQuery));
        },
        child: CustomScrollView(
          slivers: [
            PhotoSliverHeader(title: title, photo: photo, subtitle: location.label(l10n)),
            if (description.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(QSpace.page, 18, QSpace.page, 0),
                sliver: SliverToBoxAdapter(
                  child: Text(description, style: QType.body.copyWith(color: _c.inkMuted)),
                ),
              ),
            if (children.isNotEmpty) ...[
              SliverToBoxAdapter(child: QSectionHeader(title: l10n.subcategories)),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: QSpace.page),
                    scrollDirection: Axis.horizontal,
                    itemCount: children.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final child = children[i];
                      return ActionChip(
                        avatar: CircleAvatar(backgroundImage: AssetImage(categoryPhoto(child))),
                        label: Text(child.localizedName(lang)),
                        onPressed: () => context.push('/category/${child.slug}', extra: child.localizedName(lang)),
                      );
                    },
                  ),
                ),
              ),
            ],
            SliverToBoxAdapter(child: QSectionHeader(title: l10n.services)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: QSpace.page),
              sliver: servicesAsync.when(
                loading: () => SliverList.separated(
                  itemCount: 3,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, _) => const QSkeleton(height: 108, radius: QRadius.md),
                ),
                error: (e, _) => SliverToBoxAdapter(
                  child: InlineRetry(message: friendlyApiError(e), onRetry: () => ref.invalidate(servicesProvider(slug))),
                ),
                data: (services) => services.isEmpty
                    ? SliverToBoxAdapter(
                        child: QMessage(
                          compact: true,
                          icon: LucideIcons.hammer,
                          title: l10n.servicesEmptyTitle,
                          message: l10n.servicesEmptyCategory,
                        ),
                      )
                    : SliverList.separated(
                        itemCount: services.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) => ServiceRow(
                          service: services[i],
                          onTap: () => context.push('/service/${services[i].id}'),
                        ),
                      ),
              ),
            ),
            SliverToBoxAdapter(child: QSectionHeader(title: l10n.prosInCategory)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: QSpace.page),
              sliver: providersAsync.when(
                loading: () => SliverList.separated(
                  itemCount: 2,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, _) => const ProCardSkeleton(),
                ),
                error: (e, _) => SliverToBoxAdapter(
                  child: InlineRetry(
                    message: friendlyApiError(e),
                    onRetry: () => ref.invalidate(providersListProvider(providerQuery)),
                  ),
                ),
                data: (providers) => providers.isEmpty
                    ? SliverToBoxAdapter(
                        child: QMessage(
                          compact: true,
                          icon: LucideIcons.userSearch,
                          title: l10n.prosEmptyTitle,
                          message: l10n.prosEmptyCategory,
                          action: l10n.changeLocation,
                          onAction: () => context.push('/address-select'),
                        ),
                      )
                    : SliverList.separated(
                        itemCount: providers.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) => ProCard(
                          provider: providers[i],
                          onTap: () => context.push('/provider/${providers[i].id}'),
                        ),
                      ),
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: 32 + MediaQuery.paddingOf(context).bottom)),
          ],
        ),
      ),
    );
  }
}
