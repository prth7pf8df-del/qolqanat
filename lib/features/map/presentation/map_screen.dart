import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:dgis_mobile_sdk_map/dgis.dart' as sdk;
import '../../../core/network/api_client.dart';
import '../../../ds/components.dart';
import '../../../ds/marketplace.dart';
import '../../../ds/tokens.dart';
import '../../catalog/data/catalog_repository.dart';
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
  bool _showMap = false;
  Timer? _debounce;

  sdk.MapWidgetController? _controller;
  sdk.MapObjectManager? _objectManager;
  sdk.Image? _markerIcon;
  sdk.Image? _nearestIcon;
  sdk.Image? _meIcon;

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
      final loader = sdk.ImageLoader(ctx);
      Future<sdk.Image?> load(String name) async {
        try {
          return await loader.loadSVGFromAsset('assets/icons/$name.svg');
        } catch (_) {
          return null; // map still works without custom markers
        }
      }

      _markerIcon = await load('marker');
      _nearestIcon = await load('marker_nearest');
      _meIcon = await load('me');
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
    final nearest = nearestProvider(providers);
    for (final p in providers) {
      if (p.latitude == null || p.longitude == null) continue;
      final isNearest = nearest != null && p.id == nearest.id;
      final icon = isNearest ? (_nearestIcon ?? _markerIcon) : _markerIcon;
      if (icon == null) continue;
      try {
        markers.add(
          sdk.Marker(
            sdk.MarkerOptions(
              position: sdk.GeoPointWithElevation(
                latitude: sdk.Latitude(p.latitude!),
                longitude: sdk.Longitude(p.longitude!),
              ),
              icon: icon,
              anchor: const sdk.Anchor(x: 0.5, y: 1.0),
              iconWidth: sdk.LogicalPixel(isNearest ? 36 : 28),
              text: p.displayName,
              userData: p.id,
            ),
          ),
        );
      } catch (_) {
        // Skip marker if SDK API differs; map/list remain functional.
      }
    }
    // "You are here": the point the search is measured from.
    final loc = ref.read(locationControllerProvider);
    if (loc.hasCoordinates && _meIcon != null) {
      try {
        markers.add(
          sdk.Marker(
            sdk.MarkerOptions(
              position: sdk.GeoPointWithElevation(
                latitude: sdk.Latitude(loc.lat!),
                longitude: sdk.Longitude(loc.lng!),
              ),
              icon: _meIcon!,
              anchor: const sdk.Anchor(x: 0.5, y: 0.5),
              iconWidth: const sdk.LogicalPixel(30),
              text: context.l10n.youAreHere,
            ),
          ),
        );
      } catch (_) {}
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

  /// Frames both the person and [p] so the way between them is visible.
  void _showMeAndProvider(ProviderProfile p) {
    final loc = ref.read(locationControllerProvider);
    if (!loc.hasCoordinates || p.latitude == null || p.longitude == null) {
      _moveToProvider(p);
      return;
    }
    _moveTo(
      (loc.lat! + p.latitude!) / 2,
      (loc.lng! + p.longitude!) / 2,
      zoomToFit(p.distanceKm ?? 1),
    );
  }

  /// Reads the device location; the camera follows through the listener
  /// in [build]. Problems are shown as a snackbar.
  Future<void> _locateMe() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final ctrl = ref.read(locationControllerProvider.notifier);
    await ctrl.useCurrentLocation();
    if (!mounted) return;
    final loc = ref.read(locationControllerProvider);
    final issue = loc.issueMessage(l10n);
    if (issue != null) {
      messenger.showSnackBar(SnackBar(content: Text(issue)));
    } else if (loc.hasCoordinates) {
      _moveTo(loc.lat!, loc.lng!, 14);
    }
  }

  void _moveTo(double lat, double lng, double zoom) {
    final map = _controller?.map;
    try {
      map?.camera.moveToCameraPosition(
        sdk.CameraPosition(
          point: sdk.GeoPoint(
            latitude: sdk.Latitude(lat),
            longitude: sdk.Longitude(lng),
          ),
          zoom: sdk.Zoom(zoom),
          tilt: const sdk.Tilt(0),
          bearing: const sdk.Bearing(0),
        ),
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  void _onQuery(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _query = v.trim());
    });
  }

  Future<void> _filters() async {
    final c = QColors.light;
    final selected = await showModalBottomSheet<String?>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.sorting, style: QType.titleL),
              const SizedBox(height: 12),
              for (final option in [
                (null, context.l10n.sortDefault),
                ('-rating_avg', context.l10n.sortRating),
              ])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(option.$2, style: QType.bodyL),
                  trailing: Icon(
                    _ordering == option.$1
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: _ordering == option.$1 ? c.brand : c.inkSubtle,
                  ),
                  onTap: () =>
                      Navigator.pop(context, option.$1 ?? '__default__'),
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
    const c = QColors.light;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final loc = ref.watch(locationControllerProvider);
    ref.listen<LocationState>(locationControllerProvider, (prev, next) {
      if (prev?.city != next.city ||
          prev?.lat != next.lat ||
          prev?.lng != next.lng) {
        _moveTo(
          next.lat ?? next.city.latitude,
          next.lng ?? next.city.longitude,
          next.hasCoordinates ? 13 : 12,
        );
      }
    });
    final params = _params(ref);
    final providersAsync = ref.watch(providersListProvider(params));
    final services =
        ref.watch(servicesProvider(null)).valueOrNull ?? const <ServiceModel>[];
    final terms = searchTerms(_query);
    final matchingServices = terms.isEmpty
        ? const <ServiceModel>[]
        : services
              .where((s) {
                final hay = [
                  s.localizedName(lang),
                  s.name,
                  s.localizedName('en'),
                  s.localizedName('kk'),
                  s.categoryName,
                  s.localizedDescription(lang),
                ].join(' ').toLowerCase();
                return terms.any(hay.contains);
              })
              .take(8)
              .toList();

    providersAsync.whenData((items) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _renderMarkers(items);
      });
    });

    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final nearest = loc.hasCoordinates
        ? nearestProvider(providersAsync.valueOrNull ?? const [])
        : null;

    final list = CustomScrollView(
      slivers: [
        if (matchingServices.isNotEmpty) ...[
          SliverToBoxAdapter(child: QSectionHeader(title: l10n.services)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: QSpace.page),
            sliver: SliverList.separated(
              itemCount: matchingServices.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) => ServiceRow(
                service: matchingServices[i],
                onTap: () => context.push('/service/${matchingServices[i].id}'),
              ),
            ),
          ),
        ],
        if (!loc.hasCoordinates)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(QSpace.page, 8, QSpace.page, 0),
            sliver: SliverToBoxAdapter(
              child: _LocatePrompt(loading: loc.loading, onLocate: _locateMe),
            ),
          ),
        if (nearest != null) ...[
          SliverToBoxAdapter(child: QSectionHeader(title: l10n.nearestPro)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: QSpace.page),
            sliver: SliverToBoxAdapter(
              child: ProCard(
                provider: nearest,
                onTap: () => context.push('/provider/${nearest.id}'),
              ),
            ),
          ),
        ],
        SliverToBoxAdapter(
          child: QSectionHeader(
            title: loc.hasCoordinates ? l10n.prosNearby : l10n.prosInCity,
            subtitle: providersAsync.valueOrNull == null
                ? null
                : l10n.prosCount(providersAsync.valueOrNull!.length),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: QSpace.page),
          sliver: providersAsync.when(
            loading: () => SliverList.separated(
              itemCount: 3,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, _) => const ProCardSkeleton(),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: InlineRetry(
                message: friendlyApiError(e),
                onRetry: () => ref.invalidate(providersListProvider(params)),
              ),
            ),
            data: (all) {
              // The nearest one already has its own card above.
              final items = nearest == null
                  ? all
                  : all.where((p) => p.id != nearest.id).toList();
              return items.isEmpty && nearest != null
                  ? const SliverToBoxAdapter(child: SizedBox.shrink())
                  : items.isEmpty
                  ? SliverToBoxAdapter(
                      child: QMessage(
                        compact: true,
                        icon: LucideIcons.userSearch,
                        title: l10n.prosEmptyTitle,
                        message: loc.hasCoordinates
                            ? l10n.prosEmptyNearbyHint
                            : l10n.prosEmptyCityHint,
                        action: l10n.changeLocation,
                        onAction: () => context.push('/address-select'),
                      ),
                    )
                  : SliverList.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, i) => ProCard(
                        provider: items[i],
                        onTap: () => context.push('/provider/${items[i].id}'),
                      ),
                    );
            },
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: 24 + bottomInset)),
      ],
    );

    final map = _mapError != null
        ? _mapFallback(_mapError!)
        : (_controller == null || !_mapReady || dgisContext == null)
        ? const Center(child: CircularProgressIndicator())
        : Stack(
            children: [
              sdk.MapWidget(sdkContext: dgisContext!, controller: _controller!),
              Positioned(
                left: QSpace.page,
                right: QSpace.page,
                top: 8,
                child: nearest != null
                    ? _NearestBanner(
                        provider: nearest,
                        onTap: () => _showMeAndProvider(nearest),
                        onOpen: () => context.push('/provider/${nearest.id}'),
                      )
                    : !loc.hasCoordinates
                    ? _LocatePrompt(loading: loc.loading, onLocate: _locateMe)
                    : const SizedBox.shrink(),
              ),
              Positioned(
                right: QSpace.page,
                bottom: 40 + bottomInset + _MapProCard.heightFor(context) + 12,
                child: Material(
                  color: Colors.transparent,
                  elevation: 3,
                  shape: const CircleBorder(),
                  child: loc.loading
                      ? const SizedBox(
                          width: 44,
                          height: 44,
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : QGlassButton(
                          icon: LucideIcons.locateFixed,
                          tooltip: l10n.showMyLocation,
                          onPressed: _locateMe,
                        ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                // Leave room under the cards for the 2GIS logo, which the
                // SDK terms require to stay visible.
                bottom: 40 + bottomInset,
                height: _MapProCard.heightFor(context),
                child: providersAsync.maybeWhen(
                  data: (items) => items.isEmpty
                      ? const SizedBox.shrink()
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: QSpace.page,
                          ),
                          scrollDirection: Axis.horizontal,
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (context, i) => SizedBox(
                            width: 280,
                            child: _MapProCard(
                              provider: items[i],
                              nearest: items[i].id == nearest?.id,
                              onTap: () {
                                _moveToProvider(items[i]);
                                context.push('/provider/${items[i].id}');
                              },
                            ),
                          ),
                        ),
                  orElse: () => const SizedBox.shrink(),
                ),
              ),
            ],
          );

    return Scaffold(
      backgroundColor: c.surface50,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                QSpace.page,
                12,
                QSpace.page,
                0,
              ),
              child: Row(
                children: [
                  Expanded(child: Text(l10n.searchTitle, style: QType.display)),
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: false,
                        icon: const Icon(LucideIcons.list, size: 18),
                        tooltip: l10n.viewList,
                      ),
                      ButtonSegment(
                        value: true,
                        icon: const Icon(LucideIcons.map, size: 18),
                        tooltip: l10n.viewMap,
                      ),
                    ],
                    selected: {_showMap},
                    onSelectionChanged: (v) =>
                        setState(() => _showMap = v.first),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                QSpace.page,
                14,
                QSpace.page,
                10,
              ),
              child: QSearchField(
                hint: l10n.homeSearchHint,
                controller: _searchController,
                onChanged: _onQuery,
                onSubmitted: (v) => setState(() => _query = v.trim()),
                trailing: _searchController.text.isEmpty
                    ? IconButton(
                        tooltip: l10n.searchByPhoto,
                        onPressed: () => context.push('/vision'),
                        icon: Icon(LucideIcons.camera, color: c.brand),
                      )
                    : IconButton(
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).deleteButtonTooltip,
                        icon: const Icon(LucideIcons.x),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: QSpace.page),
                scrollDirection: Axis.horizontal,
                children: [
                  ActionChip(
                    avatar: Icon(LucideIcons.mapPin, size: 18, color: c.brand),
                    label: Text(
                      loc.hasCoordinates
                          ? '${loc.label(l10n)} · ${l10n.radiusKm(loc.radiusKm.toInt())}'
                          : loc.label(l10n),
                    ),
                    onPressed: () => context.push('/address-select'),
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    avatar: Icon(
                      LucideIcons.arrowUpDown,
                      size: 18,
                      color: c.brand,
                    ),
                    label: Text(
                      _ordering == null ? l10n.sortDefault : l10n.sortRating,
                    ),
                    onPressed: _filters,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: IndexedStack(
                index: _showMap ? 1 : 0,
                children: [list, map],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mapFallback(String error) {
    return QMessage(
      icon: LucideIcons.map,
      title: context.l10n.mapUnavailable,
      message: error == 'sdk'
          ? context.l10n.mapSdkMissing
          : context.l10n.mapLoadError(error),
    );
  }
}

/// Words people type for a job, mapped to words the catalogue uses, so
/// "кран" finds "Установка смесителя" and "течёт" finds "Устранение протечки".
const _synonyms = <String, List<String>>{
  'кран': ['смесител', 'протеч', 'кран'],
  'теч': ['протеч', 'сифон'],
  'засор': ['слив', 'засор'],
  'унитаз': ['унитаз', 'бачк'],
  'свет': ['светильник', 'освещ'],
  'лампа': ['светильник', 'освещ'],
  'люстр': ['светильник'],
  'кондей': ['кондиционер'],
  'клининг': ['уборк'],
  'убор': ['уборк', 'чистка'],
  'стирал': ['стиральной'],
  'мебел': ['мебел'],
  'замок': ['замка', 'замок'],
  'дверь': ['двер'],
  'плитк': ['плитк', 'затирк'],
  'краск': ['покраск'],
};

/// Lower-case search terms for [query], with catalogue synonyms added.
List<String> searchTerms(String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return const [];
  final out = <String>{q};
  for (final e in _synonyms.entries) {
    if (q.contains(e.key)) out.addAll(e.value);
  }
  return out.toList();
}

/// One-line specialist card for the carousel over the map.
class _MapProCard extends StatelessWidget {
  const _MapProCard({
    required this.provider,
    required this.onTap,
    this.nearest = false,
  });
  final ProviderProfile provider;
  final VoidCallback onTap;

  /// Marks the specialist closest to the person.
  final bool nearest;

  static double heightFor(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final text = scaler.scale(15) * 1.35 + 4 + scaler.scale(13) * 1.5;
    return 24 + (text > 48 ? text : 48) + 6;
  }

  @override
  Widget build(BuildContext context) {
    final c = QColors.light;
    final l10n = context.l10n;
    final p = provider;
    final specialty = p.services.isNotEmpty
        ? p.services.map((s) => s.categoryName).toSet().first
        : l10n.roleProvider;
    return QCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          QAvatar(name: p.displayName, url: p.avatar, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: QType.titleS,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    QRating(rating: p.ratingAvg, count: p.reviewsCount),
                    Flexible(
                      child: Text(
                        ' · ${p.distanceKm != null ? l10n.kmFromYou(p.distanceKm!.toStringAsFixed(p.distanceKm! < 10 ? 1 : 0)) : specialty}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: QType.caption.copyWith(color: c.inkMuted),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (nearest) ...[
            Icon(
              LucideIcons.navigation,
              size: 18,
              color: c.brand,
              semanticLabel: l10n.nearestPro,
            ),
            const SizedBox(width: 4),
          ],
          Icon(LucideIcons.chevronRight, size: 18, color: c.inkSubtle),
        ],
      ),
    );
  }
}

/// The specialist with the smallest known distance, or null when no
/// distances are known (no precise point, or nobody has coordinates).
ProviderProfile? nearestProvider(List<ProviderProfile> providers) {
  ProviderProfile? best;
  for (final p in providers) {
    final d = p.distanceKm;
    if (d == null) continue;
    if (best == null || d < best.distanceKm!) best = p;
  }
  return best;
}

/// A map zoom at which two points [distanceKm] apart both fit on a phone
/// screen with some margin.
double zoomToFit(double distanceKm) {
  // About 47 000 km fit across ~400 logical px at zoom 0 at our latitudes.
  final span = math.max(distanceKm, 0.2) * 2.5;
  return (math.log(47000 / span) / math.ln2).clamp(10.0, 16.0);
}

/// Asks for the device location so the nearest specialist can be found.
class _LocatePrompt extends StatelessWidget {
  const _LocatePrompt({required this.loading, required this.onLocate});
  final bool loading;
  final VoidCallback onLocate;

  @override
  Widget build(BuildContext context) {
    final c = QColors.light;
    final l10n = context.l10n;
    return QCard(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      child: Row(
        children: [
          Icon(LucideIcons.locateFixed, size: 22, color: c.brand),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.findNearestHint,
              style: QType.caption.copyWith(color: c.inkMuted),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: loading ? null : onLocate,
            child: Text(
              loading ? l10n.locationDetecting : l10n.locationDetectShort,
            ),
          ),
        ],
      ),
    );
  }
}

/// Banner over the map naming the closest specialist and the distance.
class _NearestBanner extends StatelessWidget {
  const _NearestBanner({
    required this.provider,
    required this.onTap,
    required this.onOpen,
  });
  final ProviderProfile provider;
  final VoidCallback onTap;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = QColors.light;
    final l10n = context.l10n;
    final d = provider.distanceKm!;
    return QCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      child: Row(
        children: [
          Icon(LucideIcons.navigation, size: 22, color: c.brand),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.nearestPro,
                  style: QType.caption.copyWith(color: c.inkMuted),
                ),
                Text(
                  '${provider.displayName} · ${l10n.kmFromYou(d.toStringAsFixed(d < 10 ? 1 : 0))}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: QType.titleS,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.nearestOpen,
            onPressed: onOpen,
            icon: Icon(LucideIcons.chevronRight, color: c.inkSubtle),
          ),
        ],
      ),
    );
  }
}
