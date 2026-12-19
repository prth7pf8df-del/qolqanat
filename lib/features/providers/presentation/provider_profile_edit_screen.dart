import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../auth/data/auth_controller.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../location/data/location_controller.dart';
import '../../../l10n/l10n.dart';

/// Stored by the backend as data, not shown as is.
const _defaultPriceUnit = 'за услугу';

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
      _city.text = (d['city'] ?? '').toString().isEmpty ? ref.read(locationControllerProvider).city.apiName : d['city'].toString();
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
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.profileSaved)));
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.allServicesAdded)));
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
          title: Text(context.l10n.addService),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                initialValue: selectedServiceId,
                isExpanded: true,
                decoration: InputDecoration(labelText: context.l10n.service),
                items: services.map((s) => DropdownMenuItem(value: s.id, child: Text('${s.categoryName}: ${s.name}'))).toList(),
                onChanged: (v) {
                  setS(() => selectedServiceId = v);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: pricingType,
                decoration: InputDecoration(labelText: context.l10n.price),
                items: [
                  DropdownMenuItem(value: 'fixed', child: Text(context.l10n.priceFixed)),
                  DropdownMenuItem(value: 'on_request', child: Text(context.l10n.priceNegotiable)),
                ],
                onChanged: (value) => setS(() => pricingType = value ?? 'on_request'),
              ),
              if (pricingType == 'fixed') ...[
                const SizedBox(height: 12),
                TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: context.l10n.priceTenge)),
              ],
              const SizedBox(height: 12),
              TextField(controller: descriptionCtrl, maxLines: 2, decoration: InputDecoration(labelText: context.l10n.offerDescription)),
              const SizedBox(height: 12),
              TextField(controller: experienceCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: context.l10n.serviceExperienceOptional)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.add)),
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
          'price_unit': _defaultPriceUnit,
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
    var unit = service['price_unit']?.toString() ?? _defaultPriceUnit;
    final updated = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(service['service_name']?.toString() ?? context.l10n.service),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: pricingType,
                decoration: InputDecoration(labelText: context.l10n.price),
                items: [
                  DropdownMenuItem(value: 'fixed', child: Text(context.l10n.priceFixed)),
                  DropdownMenuItem(value: 'on_request', child: Text(context.l10n.priceNegotiable)),
                ],
                onChanged: (value) => setDialogState(() => pricingType = value ?? 'on_request'),
              ),
              if (pricingType == 'fixed') ...[
                const SizedBox(height: 12),
                TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: context.l10n.priceTenge)),
              ],
              const SizedBox(height: 12),
              TextField(controller: descriptionCtrl, maxLines: 2, decoration: InputDecoration(labelText: context.l10n.offerDescription)),
              const SizedBox(height: 12),
              TextField(controller: experienceCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: context.l10n.serviceExperienceOptional)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: unit,
                decoration: InputDecoration(labelText: context.l10n.priceUnit),
                items: [
                  DropdownMenuItem(value: 'за услугу', child: Text(context.l10n.perServiceTitle)),
                  DropdownMenuItem(value: 'за час', child: Text(context.l10n.perHourTitle)),
                  DropdownMenuItem(value: 'за м²', child: Text(context.l10n.perSquareMeterTitle)),
                ],
                onChanged: (value) { if (value != null) setDialogState(() => unit = value); },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(context.l10n.cancel)),
            ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(context.l10n.save)),
          ],
        ),
      ),
    );
    if (updated != true) return;
    final price = pricingType == 'fixed' ? double.tryParse(priceCtrl.text.trim().replaceAll(',', '.')) : 0;
    if (pricingType == 'fixed' && (price == null || price <= 0)) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.validationPrice)));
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
        title: Text(context.l10n.deleteOfferConfirm),
        content: Text(context.l10n.deleteOfferHint),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(context.l10n.cancel)),
          ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(context.l10n.delete)),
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.portfolioLimit)));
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
      appBar: AppBar(title: Text(context.l10n.profileProviderProfile)),
      body: _loading
          ? const LoadingView()
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                _Section(title: context.l10n.basics, subtitle: context.l10n.basicsHint),
                const SizedBox(height: 12),
                TextField(controller: _name, decoration: InputDecoration(labelText: context.l10n.displayName)),
                const SizedBox(height: 12),
                TextField(controller: _desc, maxLines: 4, decoration: InputDecoration(labelText: context.l10n.aboutMe, hintText: context.l10n.aboutMeHint, alignLabelWithHint: true)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: TextField(controller: _exp, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: context.l10n.experienceYearsLabel))),
                    const SizedBox(width: 12),
                    Expanded(child: TextField(controller: _city, decoration: InputDecoration(labelText: context.l10n.settingsCity))),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(controller: _address, decoration: InputDecoration(labelText: context.l10n.serviceArea)),

                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                  child: SwitchListTile(
                    value: _available,
                    onChanged: (v) => setState(() => _available = v),
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.acceptingOrdersToggle, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(_available ? context.l10n.acceptingOrdersOn : context.l10n.acceptingOrdersOff, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                  ),
                ),

                const SizedBox(height: 16),
                ElevatedButton(onPressed: _saving ? null : _save, child: _saving ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(context.l10n.save)),

                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(child: _Section(title: context.l10n.servicesAndPrices, subtitle: context.l10n.servicesAndPricesHint)),
                    TextButton.icon(onPressed: _addService, icon: const Icon(LucideIcons.plus), label: Text(context.l10n.add)),
                  ],
                ),
                const SizedBox(height: 8),
                if (_myServices.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                    child: Text(context.l10n.providerServicesEmpty, style: const TextStyle(color: AppColors.muted, height: 1.45)),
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
                                Text('${s['category_name'] ?? ''} · ${s['pricing_type'] == 'fixed' && (double.tryParse(s['price']?.toString() ?? '0') ?? 0) > 0 ? formatPrice(s['price']) : context.l10n.priceNegotiable}', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                                if ((s['description'] ?? '').toString().isNotEmpty)
                                  Text(s['description'].toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                                if (s['experience_years'] != null)
                                  Text(context.l10n.serviceExperience(int.tryParse('${s['experience_years']}') ?? 0), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                              ]),
                            ),
                            Switch(value: s['is_active'] == true, onChanged: (value) => _toggleService(s, value)),
                            IconButton(tooltip: context.l10n.edit, onPressed: () => _editService(s), icon: const Icon(LucideIcons.pencil, size: 20)),
                            IconButton(tooltip: context.l10n.delete, onPressed: () => _deleteService(s['id'] as int), icon: const Icon(LucideIcons.trash2, size: 20, color: AppColors.danger)),
                          ],
                        ),
                      )),

                const SizedBox(height: 28),
                Row(children: [
                  Expanded(child: _Section(title: context.l10n.portfolio, subtitle: context.l10n.portfolioHint)),
                  TextButton.icon(onPressed: _addPortfolioPhotos, icon: const Icon(LucideIcons.imagePlus), label: Text(context.l10n.photo)),
                ]),
                if (_portfolio.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(context.l10n.portfolioEmpty, style: const TextStyle(color: AppColors.muted)),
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
                              errorBuilder: (_, _, _) => Container(width: 150, height: 116, color: AppColors.surface, child: const Icon(LucideIcons.imageOff))),
                          ),
                          Positioned(right: 5, top: 5, child: IconButton.filledTonal(
                            onPressed: () => _deletePortfolioItem(item['id'] as int),
                            icon: const Icon(LucideIcons.trash2, size: 18),
                            tooltip: context.l10n.deletePhoto,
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
