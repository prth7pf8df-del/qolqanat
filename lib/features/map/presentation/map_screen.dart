import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../providers/data/providers_repository.dart';

/// Map screen.
///
/// 2GIS Flutter SDK integration is prepared (see README) but the
/// dgis_mobile_sdk_map package requires 2GIS Maven/repo access and an SDK key.
/// To keep the app buildable in this environment, this screen provides a
/// functional provider-location discovery fallback:
/// - shows provider locations on a list
/// - allows opening provider profiles
/// - explains how to enable the live 2GIS map
///
/// When 2GIS is configured, replace this fallback with the DgisMapService +
/// MapWidget implementation (reference: ORTA project's map_tab_screen).
class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providersAsync = ref.watch(providersListProvider(const {}));
    return Scaffold(
      appBar: AppBar(title: const Text('Карта специалистов')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 180,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(colors: [Color(0xFFDCEFEB), Color(0xFFF2F7F6)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              border: Border.all(color: AppColors.border),
            ),
            child: const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.map_outlined, size: 44, color: AppColors.primary),
                  SizedBox(height: 10),
                  Text('2GIS карта подключается при наличии ключа', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16), textAlign: TextAlign.center),
                  SizedBox(height: 6),
                  Text('Добавьте 2GIS SDK key/repo (см. README). Сейчас доступен рабочий список специалистов по локации.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, height: 1.35)),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const SectionTitle(title: 'Специалисты рядом'),
          const SizedBox(height: 8),
          providersAsync.when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(message: e.toString(), onRetry: () => ref.invalidate(providersListProvider(const {}))),
            data: (items) {
              if (items.isEmpty) return const EmptyView(icon: Icons.person_search_outlined, title: 'Специалисты не найдены');
              return Column(children: items.map((p) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: const Icon(Icons.location_on_outlined, color: AppColors.primary),
                  ),
                  title: Text(p.displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text([
                    if (p.address.isNotEmpty) p.address else if (p.city.isNotEmpty) p.city else 'Кызылорда',
                    if (p.latitude != null && p.longitude != null) '📍 координаты указаны',
                  ].join(' • ')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/provider/${p.id}'),
                ),
              )).toList());
            },
          ),
        ],
      ),
    );
  }
}
