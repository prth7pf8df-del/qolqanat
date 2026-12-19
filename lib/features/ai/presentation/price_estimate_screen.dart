import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../location/data/location_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../catalog/data/catalog_repository.dart';
import '../data/ai_repository.dart';
import '../../../l10n/l10n.dart';

class PriceEstimateScreen extends ConsumerStatefulWidget {
  const PriceEstimateScreen({super.key});
  @override
  ConsumerState<PriceEstimateScreen> createState() => _PriceEstimateScreenState();
}

class _PriceEstimateScreenState extends ConsumerState<PriceEstimateScreen> {
  final _desc = TextEditingController();
  final _area = TextEditingController();
  final _qty = TextEditingController();
  final _hours = TextEditingController();
  int? _categoryId;
  int? _serviceId;
  bool _loading = false;
  Map<String, dynamic>? _result;

  @override
  void dispose() { _desc.dispose(); _area.dispose(); _qty.dispose(); _hours.dispose(); super.dispose(); }

  Future<void> _submit() async {
    setState(() { _loading = true; _result = null; });
    try {
      final res = await ref.read(aiRepositoryProvider).createPriceEstimate({
        if (_categoryId != null) 'category_id': _categoryId,
        if (_serviceId != null) 'service_id': _serviceId,
        'description': _desc.text.trim(),
        if (_area.text.trim().isNotEmpty) 'area_sqm': double.tryParse(_area.text.trim()),
        if (_qty.text.trim().isNotEmpty) 'quantity': double.tryParse(_qty.text.trim()),
        if (_hours.text.trim().isNotEmpty) 'estimated_hours': double.tryParse(_hours.text.trim()),
        'region': ref.read(locationControllerProvider).city.apiName,
      });
      setState(() => _result = res);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesProvider);
    final services = ref.watch(servicesProvider(null));
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.priceEstimate)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(context.l10n.smartPriceEstimate, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(context.l10n.priceEstimateIntro, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 16),
          cats.when(
            data: (list) => DropdownButtonFormField<int>(
              initialValue: _categoryId,
              decoration: InputDecoration(labelText: context.l10n.category),
              items: list.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
              onChanged: (v) => setState(() { _categoryId = v; _serviceId = null; }),
            ),
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text(context.l10n.categoriesLoadError(friendlyApiError(e))),
          ),
          const SizedBox(height: 12),
          services.when(
            data: (list) {
              return DropdownButtonFormField<int>(
                initialValue: _serviceId,
                decoration: InputDecoration(labelText: context.l10n.serviceOptional),
                items: list.map((s) => DropdownMenuItem(value: s.id, child: Text('${s.categoryName}: ${s.name}'))).toList(),
                onChanged: (v) => setState(() => _serviceId = v),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 12),
          TextField(controller: _desc, maxLines: 3, decoration: InputDecoration(labelText: context.l10n.taskDescription)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextField(controller: _area, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: context.l10n.areaSqm))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: _qty, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: context.l10n.quantity))),
          ]),
          const SizedBox(height: 12),
          TextField(controller: _hours, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: context.l10n.hoursOptional)),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _loading ? null : _submit, child: _loading ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(context.l10n.calculate)),
          const SizedBox(height: 20),
          if (_result != null) _EstimateResult(result: _result!),
        ],
      ),
    );
  }
}

class _EstimateResult extends StatelessWidget {
  final Map<String, dynamic> result;
  const _EstimateResult({required this.result});
  @override
  Widget build(BuildContext context) {
    final factors = (result['factors'] as List? ?? []);
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(context.l10n.preliminaryEstimate, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      const SizedBox(height: 8),
      Text('${_n(result['min_price'])} – ${_n(result['max_price'])} ₸', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.primary)),
      const SizedBox(height: 8),
      _line(context.l10n.labor, '${_n(result['labor_cost'])} ₸'),
      _line(context.l10n.materials, '${_n(result['materials_cost'])} ₸'),
      _line(context.l10n.extraCosts, '${_n(result['additional_costs'])} ₸'),
      _line(context.l10n.needsInspection, result['needs_inspection'] == true ? context.l10n.yes : context.l10n.no),
      _line(context.l10n.basedOnOrders, '${result['based_on_orders_count'] ?? 0}'),
      _line(context.l10n.basedOnOffers, '${result['based_on_providers_count'] ?? 0}'),
      const SizedBox(height: 10),
      Text(context.l10n.factors, style: const TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      ...factors.map((f) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('• $f', style: const TextStyle(color: AppColors.muted, height: 1.35)))),
      const SizedBox(height: 8),
      Text(context.l10n.estimateDisclaimer, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
    ])));
  }
  Widget _line(String k, String v) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(children: [Expanded(child: Text(k, style: const TextStyle(color: AppColors.muted))), Text(v, style: const TextStyle(fontWeight: FontWeight.w600))]));
  String _n(dynamic v) { final n = double.tryParse(v?.toString() ?? '0') ?? 0; return n.toStringAsFixed(0); }
}
