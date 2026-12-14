import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../auth/data/auth_controller.dart';
import '../../catalog/data/catalog_repository.dart';

class ProviderProfileEditScreen extends ConsumerStatefulWidget {
  const ProviderProfileEditScreen({super.key});
  @override
  ConsumerState<ProviderProfileEditScreen> createState() => _ProviderProfileEditScreenState();
}

class _ProviderProfileEditScreenState extends ConsumerState<ProviderProfileEditScreen> {
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _exp = TextEditingController();
  final _city = TextEditingController();
  final _address = TextEditingController();
  bool _available = true;
  bool _saving = false;
  bool _loading = true;
  List<Map<String, dynamic>> _myServices = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ref.read(apiClientProvider).dio.get('/auth/provider-profile/me/');
      final d = res.data as Map<String, dynamic>;
      _name.text = d['display_name'] ?? '';
      _desc.text = d['description'] ?? '';
      _exp.text = (d['experience_years'] ?? 0).toString();
      _city.text = d['city'] ?? 'Кызылорда';
      _address.text = d['address'] ?? '';
      _available = d['is_available'] ?? true;
      final svcRes = await ref.read(apiClientProvider).dio.get('/my/provider-services/');
      final list = svcRes.data is List ? svcRes.data as List : (svcRes.data['results'] as List? ?? []);
      _myServices = list.map((e) => (e as Map).cast<String, dynamic>()).toList();
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() { _name.dispose(); _desc.dispose(); _exp.dispose(); _city.dispose(); _address.dispose(); super.dispose(); }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(authControllerProvider.notifier).updateProviderProfile({
        'display_name': _name.text.trim(),
        'description': _desc.text.trim(),
        'experience_years': int.tryParse(_exp.text) ?? 0,
        'city': _city.text.trim(),
        'address': _address.text.trim(),
        'is_available': _available,
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Профиль специалиста сохранён')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    } finally { if (mounted) setState(() => _saving = false); }
  }

  Future<void> _addService() async {
    final services = await ref.read(catalogRepositoryProvider).getServices();
    if (!mounted) return;
    int? selectedServiceId;
    final priceCtrl = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setS) => AlertDialog(
      title: const Text('Добавить услугу'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        DropdownButtonFormField<int>(
          value: selectedServiceId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Услуга'),
          items: services.map((s) => DropdownMenuItem(value: s.id, child: Text('${s.categoryName}: ${s.name}'))).toList(),
          onChanged: (v) { setS(() { selectedServiceId = v; final svc = services.firstWhere((x) => x.id == v); priceCtrl.text = svc.basePrice.toStringAsFixed(0); }); },
        ),
        const SizedBox(height: 12),
        TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Цена (₸)')),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')), ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Добавить'))],
    )));
    if (ok == true && selectedServiceId != null) {
      try {
        await ref.read(apiClientProvider).dio.post('/my/provider-services/', data: {
          'service': selectedServiceId,
          'price': priceCtrl.text.trim(),
          'price_unit': 'за услугу',
          'is_active': true,
        });
        await _load();
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
      }
    }
  }

  Future<void> _deleteService(int id) async {
    try {
      await ref.read(apiClientProvider).dio.delete('/my/provider-services/$id/');
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль специалиста')),
      body: _loading ? const LoadingView() : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'Отображаемое имя')),
          const SizedBox(height: 14),
          TextField(controller: _desc, maxLines: 4, decoration: const InputDecoration(labelText: 'О себе', alignLabelWithHint: true)),
          const SizedBox(height: 14),
          TextField(controller: _exp, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Опыт (лет)')),
          const SizedBox(height: 14),
          TextField(controller: _city, decoration: const InputDecoration(labelText: 'Город')),
          const SizedBox(height: 14),
          TextField(controller: _address, decoration: const InputDecoration(labelText: 'Адрес / район работы')),
          const SizedBox(height: 8),
          SwitchListTile(value: _available, onChanged: (v) => setState(() => _available = v), title: const Text('Доступен для заказов'), contentPadding: EdgeInsets.zero),
          const SizedBox(height: 8),
          ElevatedButton(onPressed: _saving ? null : _save, child: _saving ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Сохранить профиль')),
          const SizedBox(height: 24),
          Row(children: [
            const Expanded(child: Text('Мои услуги', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
            TextButton.icon(onPressed: _addService, icon: const Icon(Icons.add), label: const Text('Добавить')),
          ]),
          const SizedBox(height: 8),
          if (_myServices.isEmpty)
            const Text('Добавьте услуги, чтобы клиенты могли вас найти и оформить заказ.', style: TextStyle(color: AppColors.muted))
          else
            ..._myServices.map((s) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(s['service_name'] ?? ''),
                subtitle: Text(s['category_name'] ?? ''),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(formatPrice(s['price']), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                  IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.danger), onPressed: () => _deleteService(s['id'] as int)),
                ]),
              ),
            )),
        ],
      ),
    );
  }
}
