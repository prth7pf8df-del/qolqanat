import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../providers/data/providers_repository.dart';
import '../data/orders_repository.dart';
import '../../../l10n/l10n.dart';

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
  final int? _propertyId = null;
  final int? _equipmentId = null;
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.selectService)));
      return;
    }
    setState(() => _submitting = true);
    try {
      final provider = await ref.read(providerDetailProvider(widget.providerId).future);
      final dateStr = _date != null
          ? '${_date!.year}-${_date!.month.toString().padLeft(2, '0')}-${_date!.day.toString().padLeft(2, '0')}'
          : null;
      final timeStr = _time != null
          ? '${_time!.hour.toString().padLeft(2, '0')}:${_time!.minute.toString().padLeft(2, '0')}:00'
          : null;
      final selected = provider.services.firstWhere((x) => x.serviceId == _selectedServiceId, orElse: () => provider.services.first);
      final order = await ref.read(ordersRepositoryProvider).createOrder(
            providerId: provider.id,
            serviceId: _selectedServiceId!,
            providerServiceId: selected.id,
            addressText: _address.text.trim(),
            description: _description.text.trim(),
            scheduledDate: dateStr,
            scheduledTime: timeStr,
            propertyId: _propertyId,
            equipmentId: _equipmentId,
            analysisId: widget.analysisId,
            photoPaths: _photos.map((p) => p.path).toList(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.orderCreated)));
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
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.orderCheckout)),
      body: providerAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: friendlyApiError(e), onRetry: () => ref.invalidate(providerDetailProvider(widget.providerId))),
        data: (p) {
          final services = p.services;
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                  child: Row(children: [
                    CircleAvatar(radius: 22, backgroundColor: AppColors.softGreen, backgroundImage: (p.avatar != null && p.avatar!.isNotEmpty) ? NetworkImage(p.avatar!) : null, child: (p.avatar == null || p.avatar!.isEmpty) ? Text(p.displayName.isNotEmpty ? p.displayName[0].toUpperCase() : 'Q', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)) : null),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(p.displayName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      const SizedBox(height: 2),
                      Text(p.city.isNotEmpty ? p.city : context.l10n.roleProvider, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                    ])),
                  ]),
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<int>(
                  value: _selectedServiceId,
                  decoration: InputDecoration(labelText: context.l10n.service),
                  items: services.map((s) => DropdownMenuItem(value: s.serviceId, child: Text(s.price > 0 ? '${s.serviceName} — ${formatPrice(s.price)}' : s.serviceName, overflow: TextOverflow.ellipsis))).toList(),
                  onChanged: (v) => setState(() => _selectedServiceId = v),
                  validator: (v) => v == null ? context.l10n.selectService : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _address,
                  decoration: InputDecoration(labelText: context.l10n.address, hintText: context.l10n.orderAddressHint, prefixIcon: const Icon(Icons.location_on_outlined)),
                  validator: (v) => (v == null || v.trim().isEmpty) ? context.l10n.orderAddressRequired : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _description,
                  maxLines: 4,
                  decoration: InputDecoration(labelText: context.l10n.orderComment, hintText: context.l10n.orderCommentHint, alignLabelWithHint: true),
                ),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(child: OutlinedButton.icon(onPressed: () async { final d = await showDatePicker(context: context, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 90)), initialDate: _date ?? DateTime.now()); if (d != null) setState(() => _date = d); }, icon: const Icon(Icons.calendar_today_outlined, size: 18), label: Text(_date == null ? context.l10n.date : '${_date!.day.toString().padLeft(2,'0')}.${_date!.month.toString().padLeft(2,'0')}.${_date!.year}'))),
                  const SizedBox(width: 10),
                  Expanded(child: OutlinedButton.icon(onPressed: () async { final t = await showTimePicker(context: context, initialTime: _time ?? TimeOfDay.now()); if (t != null) setState(() => _time = t); }, icon: const Icon(Icons.schedule_outlined, size: 18), label: Text(_time == null ? context.l10n.time : '${_time!.hour.toString().padLeft(2,'0')}:${_time!.minute.toString().padLeft(2,'0')}'))),
                ]),
                const SizedBox(height: 18),
                Row(children: [
                  Expanded(child: Text(context.l10n.photosOptional, style: const TextStyle(fontWeight: FontWeight.w600))),
                  TextButton.icon(onPressed: _photos.length >= 6 ? null : _pickPhotos, icon: const Icon(Icons.photo_library_outlined), label: Text(context.l10n.add)),
                ]),
                if (_photos.isNotEmpty)
                  Wrap(spacing: 8, runSpacing: 8, children: _photos.asMap().entries.map((e) => Stack(children: [
                    Container(width: 72, height: 72, decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)), child: const Icon(Icons.photo, color: AppColors.muted)),
                    Positioned(right: -6, top: -6, child: IconButton(onPressed: () => setState(() => _photos.removeAt(e.key)), icon: const Icon(Icons.cancel, size: 20, color: AppColors.danger))),
                  ])).toList()),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(context.l10n.confirmOrder),
                ),
                const SizedBox(height: 12),
                Text(context.l10n.orderAfterConfirm, style: const TextStyle(color: AppColors.muted, fontSize: 12, height: 1.4), textAlign: TextAlign.center),
              ],
            ),
          );
        },
      ),
    );
  }
}
