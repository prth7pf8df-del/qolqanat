import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../data/location_controller.dart';

class AddressSelectScreen extends ConsumerStatefulWidget {
  const AddressSelectScreen({super.key});

  @override
  ConsumerState<AddressSelectScreen> createState() => _AddressSelectScreenState();
}

class _AddressSelectScreenState extends ConsumerState<AddressSelectScreen> {
  late final TextEditingController _addressCtrl;
  static const _radii = [3.0, 5.0, 10.0, 20.0];

  @override
  void initState() {
    super.initState();
    final loc = ref.read(locationControllerProvider);
    _addressCtrl = TextEditingController(text: loc.address);
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = ref.watch(locationControllerProvider);
    final ctrl = ref.read(locationControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Адрес и поиск рядом')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const Text('Укажите адрес или определите местоположение, чтобы видеть подходящих специалистов рядом.', style: TextStyle(color: AppColors.muted, height: 1.45)),
          const SizedBox(height: 16),
          TextField(
            controller: _addressCtrl,
            decoration: const InputDecoration(
              labelText: 'Адрес / ориентир',
              hintText: 'Например: Кызылорда, Абай 10',
              prefixIcon: Icon(Icons.place_outlined),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: loc.loading ? null : () async {
              await ctrl.useCurrentLocation();
              final next = ref.read(locationControllerProvider);
              if (next.error == null && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Местоположение определено')));
              }
            },
            icon: loc.loading
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.my_location_rounded),
            label: Text(loc.loading ? 'Определяем...' : 'Определить моё местоположение'),
          ),
          if (loc.error != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
              child: Text(loc.error!, style: const TextStyle(color: AppColors.inkSoft, height: 1.4)),
            ),
          ],
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Текущая точка', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(loc.hasCoordinates
                  ? '${loc.label}\nКоординаты: ${loc.lat!.toStringAsFixed(5)}, ${loc.lng!.toStringAsFixed(5)}'
                  : 'Координаты не выбраны. Поиск будет работать по городу/фильтрам без расстояния.'),
              if (loc.hasCoordinates) ...[
                const SizedBox(height: 8),
                TextButton(onPressed: () => ctrl.clearCoordinates(), child: const Text('Сбросить координаты')),
              ]
            ]),
          ),
          const SizedBox(height: 20),
          const Text('Радиус поиска', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _radii.map((r) {
              final selected = loc.radiusKm == r;
              return ChoiceChip(
                label: Text('${r.toInt()} км'),
                selected: selected,
                onSelected: (_) => ctrl.setRadius(r),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () async {
              await ctrl.setManualAddress(address: _addressCtrl.text, lat: loc.lat, lng: loc.lng);
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Сохранить'),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () async {
              await ctrl.setManualAddress(address: _addressCtrl.text, lat: loc.lat, lng: loc.lng);
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Сохранить адрес без координат'),
          ),
        ],
      ),
    );
  }
}
