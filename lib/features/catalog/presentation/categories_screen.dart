import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/service_artwork.dart';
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
    return Scaffold(
      appBar: AppBar(title: Text(l10n.categories)),
      body: categories.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: friendlyApiError(e),
          onRetry: () => ref.invalidate(categoriesProvider),
        ),
        data: (all) {
          final roots = all.where((c) => c.parentId == null).toList();
          if (roots.isEmpty) {
            return EmptyView(
              icon: Icons.category_outlined,
              title: l10n.categoriesNotFound,
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(categoriesProvider),
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              itemCount: roots.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 180,
                mainAxisSpacing: 18,
                crossAxisSpacing: 14,
                childAspectRatio: 0.8,
              ),
              itemBuilder: (context, i) {
                final c = roots[i];
                return InkWell(
                  onTap: () => context.push(
                    '/category/${c.slug}',
                    extra: c.localizedName(lang),
                  ),
                  borderRadius: BorderRadius.circular(16),
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: ServiceArtwork(
                            assetPath: c.imageAsset,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            borderRadius: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Two lines reserved so every photo in a row
                      // is the same height.
                      SizedBox(
                        height: 34,
                        child: Text(
                          c.localizedName(lang),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
