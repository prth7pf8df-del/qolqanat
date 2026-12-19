import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/network/api_client.dart';
import '../../../ds/components.dart';
import '../../../ds/tokens.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../auth/data/auth_controller.dart' show apiClientProvider;
import '../../location/data/location_controller.dart';
import '../../location/presentation/pick_location_screen.dart' show PickedPoint;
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
  final _apartment = TextEditingController();
  // Exact point on the map, and the saved address it came from, if any.
  double? _lat;
  double? _lng;
  int? _addressId;
  List<Map<String, dynamic>> _saved = const [];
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
    _loadSavedAddresses();
  }

  Future<void> _loadSavedAddresses() async {
    try {
      final res = await ref.read(apiClientProvider).dio.get('/addresses/');
      final data = res.data;
      final list = (data is Map ? data['results'] : data) as List? ?? const [];
      final saved = list.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList();
      if (!mounted || saved.isEmpty) return;
      setState(() => _saved = saved);
      if (_address.text.isEmpty) _useSaved(saved.first);
    } catch (_) {
      // Saved addresses are a shortcut; the form works without them.
    }
  }

  void _useSaved(Map<String, dynamic> a) {
    setState(() {
      _addressId = a['id'] as int?;
      _address.text = (a['street'] ?? '').toString();
      _apartment.text = [a['apartment'], a['entrance'], a['floor']]
          .where((v) => v != null && v.toString().trim().isNotEmpty)
          .join(', ');
      _lat = (a['latitude'] as num?)?.toDouble();
      _lng = (a['longitude'] as num?)?.toDouble();
    });
  }

  Future<void> _pickPoint() async {
    // Unfocus the field itself: unfocusing the scope would let the route
    // restore the field (and the keyboard) when the map closes.
    FocusManager.instance.primaryFocus?.unfocus();
    final loc = ref.read(locationControllerProvider);
    final lat = _lat ?? loc.lat ?? loc.city.latitude;
    final lng = _lng ?? loc.lng ?? loc.city.longitude;
    final res = await context.push<PickedPoint>(
      Uri(path: '/pick-location', queryParameters: {'lat': '$lat', 'lng': '$lng'}).toString(),
    );
    if (!mounted) return;
    // Coming back from the map must not reopen the keyboard.
    WidgetsBinding.instance.addPostFrameCallback((_) => FocusManager.instance.primaryFocus?.unfocus());
    if (res != null) {
      setState(() {
        _lat = res.lat;
        _lng = res.lng;
        _addressId = null; // a new point is a new address
      });
    }
  }

  /// Saves the typed address with its map point, so the order carries
  /// coordinates the pro can open. Returns null if there is no point.
  Future<int?> _addressForOrder() async {
    if (_addressId != null) return _addressId;
    if (_lat == null || _lng == null) return null;
    final res = await ref.read(apiClientProvider).dio.post('/addresses/', data: {
      'label': context.l10n.orderAddressLabel,
      'city': ref.read(locationControllerProvider).city.apiName,
      'street': _address.text.trim(),
      'apartment': _apartment.text.trim(),
      'latitude': double.parse(_lat!.toStringAsFixed(6)),
      'longitude': double.parse(_lng!.toStringAsFixed(6)),
    });
    return (res.data as Map)['id'] as int?;
  }

  @override
  void dispose() { _address.dispose(); _apartment.dispose(); _description.dispose(); super.dispose(); }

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
      final addressId = await _addressForOrder();
      final apartment = _apartment.text.trim();
      final selected = provider.services.firstWhere((x) => x.serviceId == _selectedServiceId, orElse: () => provider.services.first);
      final order = await ref.read(ordersRepositoryProvider).createOrder(
            providerId: provider.id,
            serviceId: _selectedServiceId!,
            providerServiceId: selected.id,
            addressText: [_address.text.trim(), if (apartment.isNotEmpty) apartment].join(', '),
            addressId: addressId,
            description: _description.text.trim(),
            scheduledDate: dateStr,
            scheduledTime: timeStr,
            propertyId: _propertyId,
            equipmentId: _equipmentId,
            analysisId: widget.analysisId,
            photoPaths: _photos.map((p) => p.path).toList(),
          );
      // Every orders list (all tabs, both roles) must show the new order.
      ref.invalidate(myOrdersProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.requestSent)));
        // Replace the form so back returns to the specialist, not the form.
        context.pushReplacement('/order/${order.id}');
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const c = QColors.light;
    final l10n = context.l10n;
    final providerAsync = ref.watch(providerDetailProvider(widget.providerId));
    String two(int v) => v.toString().padLeft(2, '0');
    return Scaffold(
      backgroundColor: c.surface50,
      appBar: AppBar(title: Text(l10n.requestTitle)),
      body: providerAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: friendlyApiError(e), onRetry: () => ref.invalidate(providerDetailProvider(widget.providerId))),
        data: (p) {
          final services = p.services.where((s) => s.isActive).toList();
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(QSpace.page, 8, QSpace.page, 24),
              children: [
                QCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      QAvatar(name: p.displayName, url: p.avatar, size: 48),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.displayName, style: QType.titleS),
                            Text(
                              p.services.map((s) => s.categoryName).toSet().take(2).join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: QType.caption.copyWith(color: c.inkMuted, fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(QRadius.md)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(LucideIcons.messageCircle, size: 20, color: c.forest),
                      const SizedBox(width: 10),
                      Expanded(child: Text(l10n.requestHint, style: QType.body.copyWith(color: c.forest))),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Text(l10n.whatNeedsDoing, style: QType.titleM),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _description,
                  minLines: 4,
                  maxLines: 8,
                  decoration: InputDecoration(hintText: l10n.orderCommentHint, alignLabelWithHint: true),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<int>(
                  initialValue: _selectedServiceId != null && services.any((s) => s.serviceId == _selectedServiceId) ? _selectedServiceId : null,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.service, prefixIcon: const Icon(LucideIcons.wrench, size: 20)),
                  items: services
                      .map((s) => DropdownMenuItem(
                            value: s.serviceId,
                            child: Text(s.price > 0 ? '${s.serviceName} · ${formatPrice(s.price)}' : s.serviceName, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedServiceId = v),
                  validator: (v) => v == null ? l10n.selectService : null,
                ),
                const SizedBox(height: 14),
                if (_saved.isNotEmpty) ...[
                  Text(l10n.mySavedAddresses, style: QType.caption.copyWith(color: c.inkMuted)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final a in _saved.take(4))
                        ChoiceChip(
                          label: Text((a['street'] ?? a['label'] ?? '').toString(), overflow: TextOverflow.ellipsis),
                          selected: _addressId == a['id'],
                          onSelected: (_) => _useSaved(a),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _address,
                  onChanged: (_) {
                    if (_addressId != null) setState(() => _addressId = null);
                  },
                  decoration: InputDecoration(labelText: l10n.address, hintText: l10n.orderAddressHint, prefixIcon: const Icon(LucideIcons.mapPin, size: 20)),
                  validator: (v) => (v == null || v.trim().isEmpty) ? l10n.orderAddressRequired : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _apartment,
                  onChanged: (_) {
                    if (_addressId != null) setState(() => _addressId = null);
                  },
                  decoration: InputDecoration(labelText: l10n.orderApartment, prefixIcon: const Icon(LucideIcons.building2, size: 20)),
                ),
                const SizedBox(height: 10),
                QCard(
                  onTap: _pickPoint,
                  padding: const EdgeInsets.all(14),
                  color: _lat != null ? c.brandTint : null,
                  child: Row(children: [
                    Icon(_lat != null ? LucideIcons.mapPinCheck : LucideIcons.map, color: c.brand),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(_lat != null ? l10n.pointOnMapSet : l10n.pickOnMap, style: QType.titleS),
                        const SizedBox(height: 2),
                        Text(_lat != null ? l10n.pointOnMapChange : l10n.orderPointWhy, style: QType.caption.copyWith(color: c.inkMuted)),
                      ]),
                    ),
                    Icon(LucideIcons.chevronRight, color: c.inkSubtle),
                  ]),
                ),
                const SizedBox(height: 22),
                Text(l10n.whenConvenient, style: QType.titleM),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final d = await showDatePicker(context: context, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 90)), initialDate: _date ?? DateTime.now());
                          if (d != null) setState(() => _date = d);
                        },
                        icon: const Icon(LucideIcons.calendar, size: 18),
                        label: Text(_date == null ? l10n.date : '${two(_date!.day)}.${two(_date!.month)}.${_date!.year}'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final t = await showTimePicker(context: context, initialTime: _time ?? TimeOfDay.now());
                          if (t != null) setState(() => _time = t);
                        },
                        icon: const Icon(LucideIcons.clock, size: 18),
                        label: Text(_time == null ? l10n.time : '${two(_time!.hour)}:${two(_time!.minute)}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(child: Text(l10n.photosOptional, style: QType.titleM)),
                    TextButton.icon(
                      onPressed: _photos.length >= 6 ? null : _pickPhotos,
                      icon: const Icon(LucideIcons.imagePlus, size: 18),
                      label: Text(l10n.add),
                    ),
                  ],
                ),
                if (_photos.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _photos.asMap().entries.map((e) => Stack(
                          clipBehavior: Clip.none,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(QRadius.sm),
                              child: Image.file(File(e.value.path), width: 76, height: 76, fit: BoxFit.cover),
                            ),
                            Positioned(
                              right: -8,
                              top: -8,
                              child: IconButton(
                                tooltip: l10n.deletePhoto,
                                onPressed: () => setState(() => _photos.removeAt(e.key)),
                                icon: Icon(LucideIcons.circleX, size: 20, color: c.danger),
                              ),
                            ),
                          ],
                        )).toList(),
                  ),
                const SizedBox(height: 28),
                FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(l10n.sendRequest),
                ),
                const SizedBox(height: 12),
                Text(l10n.orderAfterConfirm, style: QType.caption.copyWith(color: c.inkMuted), textAlign: TextAlign.center),
              ],
            ),
          );
        },
      ),
    );
  }
}
