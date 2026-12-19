import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/location/cities.dart';
import '../../../ds/components.dart';
import '../../../ds/tokens.dart';
import '../../../core/widgets/choice_tile.dart';
import '../../../l10n/l10n.dart';
import '../data/location_controller.dart';

/// City, precise location and search radius in one place. The city is
/// always set; a device location or address narrows the search to a
/// radius around that point.
class AddressSelectScreen extends ConsumerStatefulWidget {
  const AddressSelectScreen({super.key});

  @override
  ConsumerState<AddressSelectScreen> createState() =>
      _AddressSelectScreenState();
}

class _AddressSelectScreenState extends ConsumerState<AddressSelectScreen> {
  late final TextEditingController _addressCtrl;
  static const _radii = [3.0, 5.0, 10.0, 20.0];

  @override
  void initState() {
    super.initState();
    _addressCtrl = TextEditingController(
      text: ref.read(locationControllerProvider).address,
    );
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _useDeviceLocation() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    await ref.read(locationControllerProvider.notifier).useCurrentLocation();
    final next = ref.read(locationControllerProvider);
    if (!mounted) return;
    if (next.issue == null && next.hasCoordinates) {
      _addressCtrl.clear();
      messenger.showSnackBar(SnackBar(content: Text(l10n.locationFound)));
    }
  }

  Future<void> _selectCity(City city) async {
    _addressCtrl.clear();
    await ref.read(locationControllerProvider.notifier).selectCity(city);
  }

  Future<void> _save() async {
    final navigator = Navigator.of(context);
    final loc = ref.read(locationControllerProvider);
    await ref
        .read(locationControllerProvider.notifier)
        .setManualAddress(
          address: _addressCtrl.text,
          lat: loc.lat,
          lng: loc.lng,
        );
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loc = ref.watch(locationControllerProvider);
    final ctrl = ref.read(locationControllerProvider.notifier);
    final issue = loc.issueMessage(l10n);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.locationScreenTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _Heading(l10n.settingsCity),
          const SizedBox(height: 10),
          for (final city in supportedCities) ...[
            ChoiceTile(
              title: city.localizedName(l10n),
              leading: Icon(
                LucideIcons.building2,
                color: QColors.light.brand,
              ),
              selected: loc.city == city,
              onTap: () => _selectCity(city),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 16),
          _Heading(l10n.locationPreciseTitle),
          const SizedBox(height: 6),
          Text(
            l10n.locationPreciseHint,
            style: QType.body.copyWith(color: QColors.light.inkMuted),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: loc.loading ? null : _useDeviceLocation,
            icon: loc.loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(LucideIcons.locateFixed),
            label: Text(
              loc.loading ? l10n.locationDetecting : l10n.locationDetect,
            ),
          ),
          if (issue != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: QColors.light.warningTint,
                borderRadius: BorderRadius.circular(QRadius.sm),
              ),
              child: Text(
                issue,
                style: QType.body.copyWith(color: QColors.light.ink),
              ),
            ),
          ],
          if (loc.hasCoordinates) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: QColors.light.brandTint,
                borderRadius: BorderRadius.circular(QRadius.md),
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.mapPin, color: QColors.light.brand),
                  const SizedBox(width: 10),
                  Expanded(child: Text(loc.label(l10n), style: QType.titleS)),
                  TextButton(
                    onPressed: () {
                      _addressCtrl.clear();
                      ctrl.clearCoordinates();
                    },
                    child: Text(l10n.locationReset),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _Heading(l10n.searchRadius),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in _radii)
                  ChoiceChip(
                    label: Text(l10n.radiusKm(r.toInt())),
                    selected: loc.radiusKm == r,
                    onSelected: (_) => ctrl.setRadius(r),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          TextField(
            controller: _addressCtrl,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: l10n.addressLandmark,
              hintText: l10n.addressLandmarkHint,
              prefixIcon: const Icon(LucideIcons.mapPinPen),
            ),
          ),
        ],
      ),
      bottomNavigationBar: QActionBar(
        child: FilledButton(onPressed: _save, child: Text(l10n.save)),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: QType.titleM);
}
