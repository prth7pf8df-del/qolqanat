import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:dgis_mobile_sdk_map/dgis.dart' as sdk;
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../main.dart' show dgisContext;
import '../../auth/data/auth_models.dart';
import '../../providers/data/providers_repository.dart';
import '../../location/data/location_controller.dart';
import '../../../l10n/l10n.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _ordering;

  sdk.MapWidgetController? _controller;
  sdk.MapObjectManager? _objectManager;
  sdk.Image? _markerIcon;
  /// Set when the map can't be shown: `sdk` when the 2GIS SDK did not
  /// initialise (usually a missing key), otherwise the load error text.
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
      setState(() => _mapError = 'sdk');
      return;
    }
    try {
      final start = ref.read(locationControllerProvider);
      _controller = sdk.MapWidgetController(
        ctx,
        controllerOptions: sdk.MapControllerOptions(
          position: sdk.CameraPosition(
            point: sdk.GeoPoint(
              latitude: sdk.Latitude(start.lat ?? start.city.latitude),
              longitude: sdk.Longitude(start.lng ?? start.city.longitude),
            ),
            zoom: const sdk.Zoom(12),
            tilt: const sdk.Tilt(0),
            bearing: const sdk.Bearing(0),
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
      setState(() => _mapError = '$e');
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
    _moveTo(p.latitude!, p.longitude!, 15);
  }

  void _moveTo(double lat, double lng, double zoom) {
    final map = _controller?.map;
    try {
      map?.camera.moveToCameraPosition(
        sdk.CameraPosition(
          point: sdk.GeoPoint(latitude: sdk.Latitude(lat), longitude: sdk.Longitude(lng)),
          zoom: sdk.Zoom(zoom),
          tilt: const sdk.Tilt(0),
          bearing: const sdk.Bearing(0),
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
              Text(context.l10n.sorting, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              for (final option in [(null, context.l10n.sortDefault), ('-rating_avg', context.l10n.sortRating)])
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
    final l10n = context.l10n;
    final loc = ref.watch(locationControllerProvider);
    ref.listen<LocationState>(locationControllerProvider, (prev, next) {
      if (prev?.city != next.city || prev?.lat != next.lat || prev?.lng != next.lng) {
        _moveTo(next.lat ?? next.city.latitude, next.lng ?? next.city.longitude, next.hasCoordinates ? 13 : 12);
      }
    });
    final params = _params(ref);
    final providersAsync = ref.watch(providersListProvider(params));

    // render markers when providers update
    providersAsync.whenData((items) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _renderMarkers(items);
      });
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.mapTitle)),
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
                  Expanded(child: Text(loc.label(l10n), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))),
                  if (loc.hasCoordinates)
                    Text(l10n.radiusKm(loc.radiusKm.toInt()), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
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
                      hintText: l10n.mapSearchHint,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(icon: const Icon(Icons.close), onPressed: () { _searchController.clear(); setState(() => _query = ''); })
                          : null,
                    ),
                    onSubmitted: (v) => setState(() => _query = v.trim()),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(onPressed: _filters, tooltip: l10n.sorting, icon: const Icon(Icons.tune)),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: _mapError != null
                ? _mapFallback(_mapError!)
                : (_controller == null || !_mapReady || dgisContext == null)
                    ? LoadingView(message: l10n.mapLoading)
                    : Stack(
                        children: [
                          sdk.MapWidget(sdkContext: dgisContext!, controller: _controller!),
                          Positioned(
                            left: 12, right: 12, bottom: 12,
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(12)),
                              child: Text(l10n.mapHint, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                            ),
                          ),
                        ],
                      ),
          ),
          Expanded(
            flex: 2,
            child: providersAsync.when(
              loading: () => const LoadingView(),
              error: (e, _) => ErrorView(message: friendlyApiError(e), onRetry: () => ref.invalidate(providersListProvider(params))),
              data: (items) {
                if (items.isEmpty) return EmptyView(icon: Icons.person_search_outlined, title: l10n.prosEmptyTitle, subtitle: loc.hasCoordinates ? l10n.prosEmptyNearbyHint : l10n.prosEmptyCityHint);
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
                            loc.city.localizedName(l10n),
                          if (p.reviewsCount > 0)
                            '⭐ ${p.ratingAvg.toStringAsFixed(1)} (${p.reviewsCount})'
                          else
                            l10n.noReviews,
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
          Text(context.l10n.mapUnavailable, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(error == 'sdk' ? context.l10n.mapSdkMissing : context.l10n.mapLoadError(error), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
        ],
      ),
    );
  }
}
