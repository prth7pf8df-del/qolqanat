import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_client.dart';
import '../../../ds/components.dart';
import '../../../ds/marketplace.dart';
import '../../../ds/tokens.dart';
import '../../../l10n/l10n.dart';
import '../data/catalog_repository.dart';

/// Every top-level category, reached from "See all" on the home screen.
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final categories = ref.watch(categoriesProvider);
    const grid = SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 200,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 0.95,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.allCategories)),
      body: categories.when(
        loading: () => GridView.builder(
          padding: const EdgeInsets.fromLTRB(QSpace.page, 8, QSpace.page, 28),
          gridDelegate: grid,
          itemCount: 8,
          itemBuilder: (_, _) => const QSkeleton(radius: QRadius.md),
        ),
        error: (e, _) => QMessage(
          tone: QBadgeKind.danger,
          icon: LucideIcons.wifiOff,
          title: friendlyApiError(e),
          action: l10n.retry,
          onAction: () => ref.invalidate(categoriesProvider),
        ),
        data: (all) {
          final roots = all.where((c) => c.parentId == null).toList();
          if (roots.isEmpty) {
            return QMessage(icon: LucideIcons.layoutGrid, title: l10n.categoriesNotFound);
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(categoriesProvider),
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(QSpace.page, 8, QSpace.page, 28),
              itemCount: roots.length,
              gridDelegate: grid,
              itemBuilder: (context, i) {
                final c = roots[i];
                return CategoryTile(
                  title: c.localizedName(lang),
                  subtitle: c.servicesCount > 0 ? l10n.servicesCount(c.servicesCount) : null,
                  photo: categoryPhoto(c),
                  onTap: () => context.push('/category/${c.slug}', extra: c.localizedName(lang)),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
