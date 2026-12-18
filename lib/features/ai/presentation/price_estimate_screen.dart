import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../catalog/data/catalog_repository.dart';
import '../data/ai_repository.dart';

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
        'region': 'Кызылорда',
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
      appBar: AppBar(title: const Text('Оценка стоимости')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Умная оценка цены', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          const Text('Предварительная оценка на основе данных маркетплейса и параметров задачи. Не является публичной офертой.', style: TextStyle(color: AppColors.muted)),
          const SizedBox(height: 16),
          cats.when(
            data: (list) => DropdownButtonFormField<int>(
              initialValue: _categoryId,
              decoration: const InputDecoration(labelText: 'Категория'),
              items: list.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
              onChanged: (v) => setState(() { _categoryId = v; _serviceId = null; }),
            ),
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Ошибка загрузки категорий: $e'),
          ),
          const SizedBox(height: 12),
          services.when(
            data: (list) {
              return DropdownButtonFormField<int>(
                initialValue: _serviceId,
                decoration: const InputDecoration(labelText: 'Услуга (необязательно)'),
                items: list.map((s) => DropdownMenuItem(value: s.id, child: Text('${s.categoryName}: ${s.name}'))).toList(),
                onChanged: (v) => setState(() => _serviceId = v),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 12),
          TextField(controller: _desc, maxLines: 3, decoration: const InputDecoration(labelText: 'Описание задачи')),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextField(controller: _area, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Площадь (м²)'))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: _qty, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Кол-во'))),
          ]),
          const SizedBox(height: 12),
          TextField(controller: _hours, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Оценка часов (необязательно)')),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _loading ? null : _submit, child: _loading ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Рассчитать')),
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
      const Text('Предварительная оценка', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      const SizedBox(height: 8),
      Text('${_n(result['min_price'])} – ${_n(result['max_price'])} ₸', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.primary)),
      const SizedBox(height: 8),
      _line('Работа', '${_n(result['labor_cost'])} ₸'),
      _line('Материалы', '${_n(result['materials_cost'])} ₸'),
      _line('Доп. расходы', '${_n(result['additional_costs'])} ₸'),
      _line('Нужен осмотр', result['needs_inspection'] == true ? 'Да' : 'Нет'),
      _line('Основано на заказах', '${result['based_on_orders_count'] ?? 0}'),
      _line('Основано на предложениях', '${result['based_on_providers_count'] ?? 0}'),
      const SizedBox(height: 10),
      const Text('Факторы:', style: TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      ...factors.map((f) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('• $f', style: const TextStyle(color: AppColors.muted, height: 1.35)))),
      const SizedBox(height: 8),
      const Text('Это предварительная оценка, не оферта и не финальная цена.', style: TextStyle(fontSize: 12, color: AppColors.muted)),
    ])));
  }
  Widget _line(String k, String v) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(children: [Expanded(child: Text(k, style: const TextStyle(color: AppColors.muted))), Text(v, style: const TextStyle(fontWeight: FontWeight.w600))]));
  String _n(dynamic v) { final n = double.tryParse(v?.toString() ?? '0') ?? 0; return n.toStringAsFixed(0); }
}
