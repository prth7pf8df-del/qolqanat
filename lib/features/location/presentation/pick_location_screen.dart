import 'package:dgis_mobile_sdk_map/dgis.dart' as sdk;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../ds/components.dart';
import '../../../ds/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../main.dart' show dgisContext;
import '../data/location_controller.dart';

/// A picked point on the map.
typedef PickedPoint = ({double lat, double lng});

/// Full-screen map with a fixed pin in the middle: the user moves the map
/// under the pin and confirms. Pops a [PickedPoint].
class PickLocationScreen extends ConsumerStatefulWidget {
  const PickLocationScreen({super.key, this.lat, this.lng});
  final double? lat;
  final double? lng;

  @override
  ConsumerState<PickLocationScreen> createState() => _PickLocationScreenState();
}

class _PickLocationScreenState extends ConsumerState<PickLocationScreen> {
  sdk.MapWidgetController? _controller;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final ctx = dgisContext;
    if (ctx == null) {
      setState(() => _failed = true);
      return;
    }
    try {
      final loc = ref.read(locationControllerProvider);
      final lat = widget.lat ?? loc.lat ?? loc.city.latitude;
      final lng = widget.lng ?? loc.lng ?? loc.city.longitude;
      _controller = sdk.MapWidgetController(
        ctx,
        controllerOptions: sdk.MapControllerOptions(
          position: sdk.CameraPosition(
            point: sdk.GeoPoint(latitude: sdk.Latitude(lat), longitude: sdk.Longitude(lng)),
            zoom: sdk.Zoom(widget.lat != null ? 17 : 13),
            tilt: const sdk.Tilt(0),
            bearing: const sdk.Bearing(0),
          ),
        ),
      );
      await _controller!.mapAsync;
      if (mounted) setState(() => _ready = true);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _confirm() {
    final point = _controller?.map?.camera.position.point;
    if (point == null) return;
    context.pop<PickedPoint>((lat: point.latitude.value, lng: point.longitude.value));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = QColors.light;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.pickOnMap)),
      body: _failed
          ? QMessage(icon: LucideIcons.mapPinOff, title: l10n.mapUnavailable)
          : !_ready
              ? const Center(child: CircularProgressIndicator())
              : Stack(children: [
                  sdk.MapWidget(sdkContext: dgisContext!, controller: _controller!),
                  // The pin's tip marks the centre of the map.
                  IgnorePointer(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 40),
                        child: Icon(LucideIcons.mapPin, size: 44, color: c.forest),
                      ),
                    ),
                  ),
                  Positioned(
                    left: QSpace.page,
                    right: QSpace.page,
                    top: 12,
                    child: QCard(
                      padding: const EdgeInsets.all(12),
                      child: Text(l10n.pickOnMapHint, style: QType.body),
                    ),
                  ),
                ]),
      bottomNavigationBar: _ready
          ? QActionBar(child: FilledButton(onPressed: _confirm, child: Text(l10n.pickThisPoint)))
          : null,
    );
  }
}
