import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/location/cities.dart';
import '../../../core/theme/app_theme.dart';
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
              leading: const Icon(
                LucideIcons.building2,
                color: AppColors.primary,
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
            style: const TextStyle(color: AppColors.muted, height: 1.45),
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
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                issue,
                style: const TextStyle(color: AppColors.inkSoft, height: 1.4),
              ),
            ),
          ],
          if (loc.hasCoordinates) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.softGreen,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(LucideIcons.mapPin, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      loc.label(l10n),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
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
          const SizedBox(height: 24),
          ElevatedButton(onPressed: _save, child: Text(l10n.save)),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
  );
}
