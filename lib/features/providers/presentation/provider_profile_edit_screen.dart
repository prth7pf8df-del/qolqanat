import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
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
  List<Map<String, dynamic>> _portfolio = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final api = ref.read(apiClientProvider).dio;
      final res = await api.get('/auth/provider-profile/me/');
      final d = res.data as Map<String, dynamic>;
      _name.text = d['display_name'] ?? '';
      _desc.text = d['description'] ?? '';
      _exp.text = (d['experience_years'] ?? 0).toString();
      _city.text = (d['city'] ?? '').toString().isEmpty ? 'Кызылорда' : d['city'].toString();
      _address.text = d['address'] ?? '';
      _available = d['is_available'] ?? true;
      final svcRes = await api.get('/my/provider-services/');
      final list = svcRes.data is List ? svcRes.data as List : (svcRes.data['results'] as List? ?? []);
      _myServices = list.map((e) => (e as Map).cast<String, dynamic>()).toList();
      final portfolioRes = await api.get('/auth/provider-profile/me/portfolio/');
      final portfolioList = portfolioRes.data is List ? portfolioRes.data as List : (portfolioRes.data['results'] as List? ?? []);
      _portfolio = portfolioList.map((e) => (e as Map).cast<String, dynamic>()).toList();
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _exp.dispose();
    _city.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(authControllerProvider.notifier).updateProviderProfile({
        'display_name': _name.text.trim(),
        'description': _desc.text.trim(),
        'experience_years': int.tryParse(_exp.text.trim()) ?? 0,
        'city': _city.text.trim(),
        'address': _address.text.trim(),
        'is_available': _available,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Профиль сохранён')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _addService() async {
    final catalogServices = await ref.read(catalogRepositoryProvider).getServices();
    final existingServiceIds = _myServices.map((e) => e['service']).whereType<int>().toSet();
    final services = catalogServices.where((service) => !existingServiceIds.contains(service.id)).toList();
    if (!mounted) return;
    if (services.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Все доступные услуги уже добавлены.')));
      return;
    }
    int? selectedServiceId;
    final priceCtrl = TextEditingController();
    final descriptionCtrl = TextEditingController();
    final experienceCtrl = TextEditingController();
    var pricingType = 'on_request';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Добавить услугу'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                initialValue: selectedServiceId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Услуга'),
                items: services.map((s) => DropdownMenuItem(value: s.id, child: Text('${s.categoryName}: ${s.name}'))).toList(),
                onChanged: (v) {
                  setS(() => selectedServiceId = v);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: pricingType,
                decoration: const InputDecoration(labelText: 'Стоимость'),
                items: const [
                  DropdownMenuItem(value: 'fixed', child: Text('Фиксированная цена')),
                  DropdownMenuItem(value: 'on_request', child: Text('Цена договорная')),
                ],
                onChanged: (value) => setS(() => pricingType = value ?? 'on_request'),
              ),
              if (pricingType == 'fixed') ...[
                const SizedBox(height: 12),
                TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Цена (₸)')),
              ],
              const SizedBox(height: 12),
              TextField(controller: descriptionCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Описание предложения')),
              const SizedBox(height: 12),
              TextField(controller: experienceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Опыт этой услуги (лет, необязательно)')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Добавить')),
          ],
        ),
      ),
    );
    if (ok == true && selectedServiceId != null) {
      try {
        await ref.read(apiClientProvider).dio.post('/my/provider-services/', data: {
          'service': selectedServiceId,
          'pricing_type': pricingType,
          'price': pricingType == 'fixed' ? priceCtrl.text.trim() : '0',
          'price_unit': 'за услугу',
          'description': descriptionCtrl.text.trim(),
          if (experienceCtrl.text.trim().isNotEmpty) 'experience_years': int.tryParse(experienceCtrl.text.trim()),
          'is_active': true,
        });
        await _load();
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
      }
    }
  }

  Future<void> _editService(Map<String, dynamic> service) async {
    final priceCtrl = TextEditingController(text: service['price']?.toString() ?? '');
    final descriptionCtrl = TextEditingController(text: service['description']?.toString() ?? '');
    final experienceCtrl = TextEditingController(text: service['experience_years']?.toString() ?? '');
    var pricingType = service['pricing_type']?.toString() ?? 'fixed';
    var unit = service['price_unit']?.toString() ?? 'за услугу';
    final updated = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(service['service_name']?.toString() ?? 'Услуга'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: pricingType,
                decoration: const InputDecoration(labelText: 'Стоимость'),
                items: const [
                  DropdownMenuItem(value: 'fixed', child: Text('Фиксированная цена')),
                  DropdownMenuItem(value: 'on_request', child: Text('Цена договорная')),
                ],
                onChanged: (value) => setDialogState(() => pricingType = value ?? 'on_request'),
              ),
              if (pricingType == 'fixed') ...[
                const SizedBox(height: 12),
                TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Цена (₸)')),
              ],
              const SizedBox(height: 12),
              TextField(controller: descriptionCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Описание предложения')),
              const SizedBox(height: 12),
              TextField(controller: experienceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Опыт этой услуги (лет, необязательно)')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: unit,
                decoration: const InputDecoration(labelText: 'Единица'),
                items: const [
                  DropdownMenuItem(value: 'за услугу', child: Text('За услугу')),
                  DropdownMenuItem(value: 'за час', child: Text('За час')),
                  DropdownMenuItem(value: 'за м²', child: Text('За м²')),
                ],
                onChanged: (value) { if (value != null) setDialogState(() => unit = value); },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Отмена')),
            ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Сохранить')),
          ],
        ),
      ),
    );
    if (updated != true) return;
    final price = pricingType == 'fixed' ? double.tryParse(priceCtrl.text.trim().replaceAll(',', '.')) : 0;
    if (pricingType == 'fixed' && (price == null || price <= 0)) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Укажите корректную цену')));
      return;
    }
    try {
      await ref.read(apiClientProvider).dio.patch('/my/provider-services/${service['id']}/', data: {
        'price': price ?? 0,
        'pricing_type': pricingType,
        'price_unit': unit,
        'description': descriptionCtrl.text.trim(),
        'experience_years': experienceCtrl.text.trim().isEmpty ? null : int.tryParse(experienceCtrl.text.trim()),
      });
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    }
  }

  Future<void> _toggleService(Map<String, dynamic> service, bool isActive) async {
    try {
      await ref.read(apiClientProvider).dio.patch(
        '/my/provider-services/${service['id']}/',
        data: {'is_active': isActive},
      );
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    }
  }

  Future<void> _deleteService(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Удалить предложение?'),
        content: const Text('Предложение нельзя удалить, пока по нему есть активный заказ.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Удалить')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(apiClientProvider).dio.delete('/my/provider-services/$id/');
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    }
  }

  Future<void> _addPortfolioPhotos() async {
    final remaining = 12 - _portfolio.length;
    if (remaining <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('В портфолио можно добавить до 12 фотографий.')));
      return;
    }
    final files = await ImagePicker().pickMultiImage(imageQuality: 80);
    if (files.isEmpty || !mounted) return;
    try {
      for (final file in files.take(remaining)) {
        await ref.read(apiClientProvider).dio.post(
          '/auth/provider-profile/me/portfolio/',
          data: FormData.fromMap({
            'image': await MultipartFile.fromFile(file.path, filename: file.path.split(RegExp(r'[\\/]')).last),
          }),
        );
      }
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    }
  }

  Future<void> _deletePortfolioItem(int id) async {
    try {
      await ref.read(apiClientProvider).dio.delete('/auth/provider-profile/me/portfolio/$id/');
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль специалиста')),
      body: _loading
          ? const LoadingView()
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                const _Section(title: 'Основное', subtitle: 'Это увидят клиенты в вашем профиле.'),
                const SizedBox(height: 12),
                TextField(controller: _name, decoration: const InputDecoration(labelText: 'Имя или название')),
                const SizedBox(height: 12),
                TextField(controller: _desc, maxLines: 4, decoration: const InputDecoration(labelText: 'О себе', hintText: 'Коротко: опыт, специализация, подход к работе', alignLabelWithHint: true)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: TextField(controller: _exp, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Опыт (лет)'))),
                    const SizedBox(width: 12),
                    Expanded(child: TextField(controller: _city, decoration: const InputDecoration(labelText: 'Город'))),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(controller: _address, decoration: const InputDecoration(labelText: 'Район выезда / адрес')),

                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                  child: SwitchListTile(
                    value: _available,
                    onChanged: (v) => setState(() => _available = v),
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Принимаю заказы', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(_available ? 'Клиенты могут отправлять заявки' : 'Вы временно скрыты из поиска по доступности', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                  ),
                ),

                const SizedBox(height: 16),
                ElevatedButton(onPressed: _saving ? null : _save, child: _saving ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Сохранить')),

                const SizedBox(height: 28),
                Row(
                  children: [
                    const Expanded(child: _Section(title: 'Услуги и цены', subtitle: 'Добавьте услуги, чтобы клиенты могли оформить заказ.')),
                    TextButton.icon(onPressed: _addService, icon: const Icon(Icons.add), label: const Text('Добавить')),
                  ],
                ),
                const SizedBox(height: 8),
                if (_myServices.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                    child: const Text('Услуг пока нет. Добавьте первую услугу — это главный шаг, чтобы получать заказы.', style: TextStyle(color: AppColors.muted, height: 1.45)),
                  )
                else
                  ..._myServices.map((s) => Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(s['service_name']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                                const SizedBox(height: 2),
                                Text('${s['category_name'] ?? ''} · ${s['pricing_type'] == 'fixed' && (double.tryParse(s['price']?.toString() ?? '0') ?? 0) > 0 ? formatPrice(s['price']) : 'Цена договорная'}', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                                if ((s['description'] ?? '').toString().isNotEmpty)
                                  Text(s['description'].toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                                if (s['experience_years'] != null)
                                  Text('Опыт по услуге: ${s['experience_years']} лет', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                              ]),
                            ),
                            Switch(value: s['is_active'] == true, onChanged: (value) => _toggleService(s, value)),
                            IconButton(tooltip: 'Изменить', onPressed: () => _editService(s), icon: const Icon(Icons.edit_outlined, size: 20)),
                            IconButton(tooltip: 'Удалить', onPressed: () => _deleteService(s['id'] as int), icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.danger)),
                          ],
                        ),
                      )),

                const SizedBox(height: 28),
                Row(children: [
                  const Expanded(child: _Section(title: 'Портфолио', subtitle: 'Добавьте фотографии выполненных работ.')),
                  TextButton.icon(onPressed: _addPortfolioPhotos, icon: const Icon(Icons.add_photo_alternate_outlined), label: const Text('Фото')),
                ]),
                if (_portfolio.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Фотографий пока нет.', style: TextStyle(color: AppColors.muted)),
                  )
                else
                  SizedBox(
                    height: 116,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _portfolio.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final item = _portfolio[index];
                        return Stack(children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(item['image']?.toString() ?? '', width: 150, height: 116, fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(width: 150, height: 116, color: AppColors.surface, child: const Icon(Icons.broken_image_outlined))),
                          ),
                          Positioned(right: 5, top: 5, child: IconButton.filledTonal(
                            onPressed: () => _deletePortfolioItem(item['id'] as int),
                            icon: const Icon(Icons.delete_outline, size: 18),
                            tooltip: 'Удалить фото',
                          )),
                        ]);
                      },
                    ),
                  ),
              ],
            ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String subtitle;
  const _Section({required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.2)),
      const SizedBox(height: 4),
      Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 13, height: 1.4)),
    ]);
  }
}
