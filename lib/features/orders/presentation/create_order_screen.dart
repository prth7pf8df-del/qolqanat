import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../providers/data/providers_repository.dart';
import '../../home/data/home_repository.dart';
import '../data/orders_repository.dart';

class CreateOrderScreen extends ConsumerStatefulWidget {
  final int providerId;
  final int? serviceId;
  final String? initialDescription;
  final int? analysisId;
  const CreateOrderScreen({super.key, required this.providerId, this.serviceId, this.initialDescription, this.analysisId});
  @override
  ConsumerState<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends ConsumerState<CreateOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _address = TextEditingController();
  final _description = TextEditingController();
  DateTime? _date;
  TimeOfDay? _time;
  int? _selectedServiceId;
  int? _propertyId;
  int? _equipmentId;
  bool _submitting = false;
  final List<XFile> _photos = [];

  @override
  void initState() {
    super.initState();
    _selectedServiceId = widget.serviceId;
    if (widget.initialDescription != null && widget.initialDescription!.isNotEmpty) {
      _description.text = widget.initialDescription!;
    }
  }

  @override
  void dispose() { _address.dispose(); _description.dispose(); super.dispose(); }

  Future<void> _pickPhotos() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(imageQuality: 75);
    if (picked.isNotEmpty) setState(() => _photos.addAll(picked.take(6 - _photos.length)));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedServiceId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Выберите услугу')));
      return;
    }
    setState(() => _submitting = true);
    try {
      final provider = await ref.read(providerDetailProvider(widget.providerId).future);
      final selectedOffer = provider.services.firstWhere((offer) => offer.serviceId == _selectedServiceId);
      final repo = ref.read(ordersRepositoryProvider);
      final order = await repo.createOrder(
        providerId: widget.providerId,
        serviceId: _selectedServiceId!,
        providerServiceId: selectedOffer.id,
        addressText: _address.text.trim(),
        description: _description.text.trim(),
        scheduledDate: _date != null ? '${_date!.year}-${_date!.month.toString().padLeft(2,'0')}-${_date!.day.toString().padLeft(2,'0')}' : null,
        scheduledTime: _time != null ? '${_time!.hour.toString().padLeft(2,'0')}:${_time!.minute.toString().padLeft(2,'0')}' : null,
        photoPaths: _photos.map((e) => e.path).toList(),
        analysisId: widget.analysisId,
        propertyId: _propertyId,
        equipmentId: _equipmentId,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Заказ создан')));
        context.go('/order/${order.id}');
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final providerAsync = ref.watch(providerDetailProvider(widget.providerId));
    final propertiesAsync = ref.watch(propertiesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Оформление заказа')),
      body: providerAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: e.toString(), onRetry: () => ref.invalidate(providerDetailProvider(widget.providerId))),
        data: (p) {
          final services = p.services;
          if (_selectedServiceId == null && services.isNotEmpty) {
            _selectedServiceId = services.first.serviceId;
          }
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Специалист: ${p.displayName}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  initialValue: _selectedServiceId,
                  decoration: const InputDecoration(labelText: 'Услуга'),
                  items: services.map((s) => DropdownMenuItem(value: s.serviceId, child: Text('${s.serviceName} — ${s.pricingType == 'fixed' && s.price > 0 ? formatPrice(s.price) : 'Цена договорная'}'))).toList(),
                  onChanged: (v) {
                    setState(() {
                      _selectedServiceId = v;
                    });
                  },
                  validator: (v) => v == null ? 'Выберите услугу' : null,
                ),
                const SizedBox(height: 14),
                if (propertiesAsync.hasValue && propertiesAsync.value!.isNotEmpty) ...[
                  DropdownButtonFormField<int>(
                    initialValue: _propertyId,
                    decoration: const InputDecoration(labelText: 'Объект в «Мой дом» (необязательно)'),
                    items: [
                      const DropdownMenuItem<int>(value: null, child: Text('Не связывать с объектом')),
                      ...propertiesAsync.value!.map((property) => DropdownMenuItem<int>(
                        value: property['id'] as int,
                        child: Text(property['name']?.toString() ?? 'Объект'),
                      )),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _propertyId = value;
                        _equipmentId = null;
                        if (value != null) {
                          final property = propertiesAsync.value!.firstWhere((item) => item['id'] == value);
                          final address = property['address']?.toString() ?? '';
                          if (address.isNotEmpty) _address.text = address;
                        }
                      });
                    },
                  ),
                  if (_propertyId != null) ...[
                    const SizedBox(height: 12),
                    Builder(builder: (context) {
                      final selected = propertiesAsync.value!.firstWhere((item) => item['id'] == _propertyId);
                      final equipment = (selected['equipment'] as List? ?? [])
                          .map((item) => (item as Map).cast<String, dynamic>())
                          .toList();
                      if (equipment.isEmpty) return const SizedBox.shrink();
                      return DropdownButtonFormField<int>(
                        initialValue: _equipmentId,
                        decoration: const InputDecoration(labelText: 'Техника, связанная с заявкой (необязательно)'),
                        items: [
                          const DropdownMenuItem<int>(value: null, child: Text('Не выбрана')),
                          ...equipment.map((item) => DropdownMenuItem<int>(
                            value: item['id'] as int,
                            child: Text(item['name']?.toString() ?? 'Техника'),
                          )),
                        ],
                        onChanged: (value) => setState(() => _equipmentId = value),
                      );
                    }),
                  ],
                  const SizedBox(height: 14),
                ],
                TextFormField(
                  controller: _description,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Опишите задачу', alignLabelWithHint: true, hintText: 'Например: нужно установить розетку в кухне...'),
                  validator: (v) => (v == null || v.trim().length < 5) ? 'Опишите задачу подробнее' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _address,
                  decoration: const InputDecoration(labelText: 'Адрес', prefixIcon: Icon(Icons.location_on_outlined), hintText: 'Город, улица, дом, квартира'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Укажите адрес' : null,
                ),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(child: OutlinedButton.icon(
                    onPressed: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(context: context, firstDate: now, lastDate: now.add(const Duration(days: 90)), initialDate: _date ?? now);
                      if (picked != null) setState(() => _date = picked);
                    },
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(_date == null ? 'Дата' : '${_date!.day.toString().padLeft(2,'0')}.${_date!.month.toString().padLeft(2,'0')}.${_date!.year}'),
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showTimePicker(context: context, initialTime: _time ?? TimeOfDay.now());
                      if (picked != null) setState(() => _time = picked);
                    },
                    icon: const Icon(Icons.access_time),
                    label: Text(_time == null ? 'Время' : '${_time!.hour.toString().padLeft(2,'0')}:${_time!.minute.toString().padLeft(2,'0')}'),
                  )),
                ]),
                const SizedBox(height: 14),
                if (services.isNotEmpty)
                  Text(
                    services.firstWhere((offer) => offer.serviceId == _selectedServiceId, orElse: () => services.first).pricingType == 'fixed'
                        ? 'Цена будет зафиксирована по предложению специалиста при создании заказа.'
                        : 'Стоимость специалист согласует после уточнения задачи.',
                    style: const TextStyle(color: AppColors.muted),
                  ),
                const SizedBox(height: 16),
                Row(children: [
                  const Expanded(child: Text('Фото (необязательно)', style: TextStyle(fontWeight: FontWeight.w600))),
                  TextButton.icon(onPressed: _photos.length >= 6 ? null : _pickPhotos, icon: const Icon(Icons.photo_library_outlined), label: const Text('Добавить'))
                ]),
                if (_photos.isNotEmpty)
                  Wrap(spacing: 8, runSpacing: 8, children: _photos.asMap().entries.map((e) => Stack(children: [
                    Container(width: 76, height: 76, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.image, color: AppColors.muted)),
                    Positioned(right: 0, top: 0, child: GestureDetector(onTap: () => setState(() => _photos.removeAt(e.key)), child: Container(decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle), padding: const EdgeInsets.all(2), child: const Icon(Icons.close, size: 14, color: Colors.white)))),
                  ])).toList()),
                const SizedBox(height: 24),
                ElevatedButton(onPressed: _submitting ? null : _submit, child: _submitting ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Отправить заявку')),
                const SizedBox(height: 12),
                const Text('Оплата в приложении — тестовая. Реальные средства не списываются.', style: TextStyle(color: AppColors.muted, fontSize: 12), textAlign: TextAlign.center),
              ],
            ),
          );
        },
      ),
    );
  }
}
