import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:dgis_mobile_sdk_map/dgis.dart' as sdk;
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../main.dart' show dgisContext;
import '../../auth/data/auth_models.dart';
import '../../providers/data/providers_repository.dart';
import '../../location/data/location_controller.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  static const double _defaultLat = 44.8488;
  static const double _defaultLng = 65.4823;

  final _searchController = TextEditingController();
  String _query = '';
  String? _ordering;

  sdk.MapWidgetController? _controller;
  sdk.MapObjectManager? _objectManager;
  sdk.Image? _markerIcon;
  String? _mapError;
  bool _mapReady = false;
  List<ProviderProfile> _lastProviders = const [];

  ProviderQuery _params(WidgetRef ref) {
    final loc = ref.read(locationControllerProvider);
    return ProviderQuery({
      'search': _query.isEmpty ? null : _query,
      'ordering': _ordering,
      ...loc.toProviderParams(),
    });
  }

  @override
  void initState() {
    super.initState();
    _initMap();
  }

  Future<void> _initMap() async {
    final ctx = dgisContext;
    if (ctx == null) {
      setState(() => _mapError = '2GIS SDK не инициализирован. Проверьте dgissdk.key и конфигурацию SDK.');
      return;
    }
    try {
      _controller = sdk.MapWidgetController(
        ctx,
        controllerOptions: sdk.MapControllerOptions(
          position: const sdk.CameraPosition(
            point: sdk.GeoPoint(
              latitude: sdk.Latitude(_defaultLat),
              longitude: sdk.Longitude(_defaultLng),
            ),
            zoom: sdk.Zoom(12),
            tilt: sdk.Tilt(0),
            bearing: sdk.Bearing(0),
          ),
        ),
      );
      final map = await _controller!.mapAsync;
      if (!mounted) return;
      _objectManager = sdk.MapObjectManager(map);
      try {
        _markerIcon = await sdk.ImageLoader(ctx).loadSVGFromAsset('assets/icons/marker.svg');
      } catch (_) {
        _markerIcon = null; // map still works without custom markers
      }
      setState(() => _mapReady = true);
      _renderMarkers(_lastProviders);
    } catch (e) {
      if (!mounted) return;
      setState(() => _mapError = 'Не удалось загрузить карту 2GIS: $e');
    }
  }

  void _renderMarkers(List<ProviderProfile> providers) {
    _lastProviders = providers;
    final mgr = _objectManager;
    if (mgr == null) return;
    mgr.removeAll();
    final markers = <sdk.Marker>[];
    for (final p in providers) {
      if (p.latitude == null || p.longitude == null) continue;
      if (_markerIcon == null) continue;
      try {
        markers.add(sdk.Marker(
          sdk.MarkerOptions(
            position: sdk.GeoPointWithElevation(
              latitude: sdk.Latitude(p.latitude!),
              longitude: sdk.Longitude(p.longitude!),
            ),
            icon: _markerIcon!,
            anchor: const sdk.Anchor(x: 0.5, y: 1.0),
            iconWidth: const sdk.LogicalPixel(28),
            text: p.displayName,
            userData: p.id,
          ),
        ));
      } catch (_) {
        // Skip marker if SDK API differs; map/list remain functional.
      }
    }
    if (markers.isNotEmpty) {
      try {
        mgr.addObjects(markers);
      } catch (_) {}
    }
  }

  void _moveToProvider(ProviderProfile p) {
    if (p.latitude == null || p.longitude == null) return;
    final map = _controller?.map;
    try {
      map?.camera.moveToCameraPosition(
        sdk.CameraPosition(
          point: sdk.GeoPoint(latitude: sdk.Latitude(p.latitude!), longitude: sdk.Longitude(p.longitude!)),
          zoom: sdk.Zoom(15),
          tilt: sdk.Tilt(0),
          bearing: sdk.Bearing(0),
        ),
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    _searchController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _filters() async {
    final selected = await showModalBottomSheet<String?>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Сортировка', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              for (final option in [(null, 'По умолчанию'), ('-rating_avg', 'По рейтингу')])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(option.$2),
                  trailing: Icon(_ordering == option.$1 ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, color: _ordering == option.$1 ? AppColors.primary : AppColors.muted),
                  onTap: () => Navigator.pop(context, option.$1 ?? '__default__'),
                ),
            ],
          ),
        ),
      ),
    );
    if (selected == null) return;
    setState(() => _ordering = selected == '__default__' ? null : selected);
  }

  @override
  Widget build(BuildContext context) {
        final loc = ref.watch(locationControllerProvider);
    final params = _params(ref);
    final providersAsync = ref.watch(providersListProvider(params));

    // render markers when providers update
    providersAsync.whenData((items) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _renderMarkers(items);
      });
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Карта специалистов')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: InkWell(
              onTap: () => context.push('/address-select'),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                child: Row(children: [
                  const Icon(Icons.location_on_outlined, size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(child: Text(loc.address.isNotEmpty ? loc.address : loc.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))),
                  Text('${loc.radiusKm.toInt()} ??', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.muted),
                ]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Поиск специалиста...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(icon: const Icon(Icons.close), onPressed: () { _searchController.clear(); setState(() => _query = ''); })
                          : null,
                    ),
                    onSubmitted: (v) => setState(() => _query = v.trim()),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(onPressed: _filters, icon: const Icon(Icons.tune)),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: _mapError != null
                ? _mapFallback(_mapError!)
                : (_controller == null || !_mapReady || dgisContext == null)
                    ? const LoadingView(message: 'Загружаем карту 2GIS...')
                    : Stack(
                        children: [
                          sdk.MapWidget(sdkContext: dgisContext!, controller: _controller!),
                          Positioned(
                            left: 12, right: 12, bottom: 12,
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(12)),
                              child: const Text('Интерактивная карта 2GIS. Выберите специалиста из списка ниже, чтобы открыть профиль.', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                            ),
                          ),
                        ],
                      ),
          ),
          Expanded(
            flex: 2,
            child: providersAsync.when(
              loading: () => const LoadingView(),
              error: (e, _) => ErrorView(message: e.toString(), onRetry: () => ref.invalidate(providersListProvider(params))),
              data: (items) {
                if (items.isEmpty) return const EmptyView(icon: Icons.person_search_outlined, title: 'Специалисты не найдены');
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final p = items[i];
                    final hasGeo = p.latitude != null && p.longitude != null;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                          child: Icon(hasGeo ? Icons.location_on : Icons.person_outline, color: AppColors.primary),
                        ),
                        title: Text(p.displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text([
                          if (p.address.isNotEmpty)
                            p.address
                          else if (p.city.isNotEmpty)
                            p.city
                          else
                            'Кызылорда',
                          if (p.reviewsCount > 0)
                            '⭐ ${p.ratingAvg.toStringAsFixed(1)} (${p.reviewsCount})'
                          else
                            'Нет отзывов',
                        ].join(' • ')),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          _moveToProvider(p);
                          context.push('/provider/${p.id}');
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapFallback(String error) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.map_outlined, size: 42, color: AppColors.accent),
          const SizedBox(height: 10),
          const Text('Карта 2GIS временно недоступна', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(error, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
        ],
      ),
    );
  }
}
