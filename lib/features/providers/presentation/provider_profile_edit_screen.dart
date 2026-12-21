import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import '../../../core/media/photos.dart';
import '../../../ds/components.dart';
import '../../../ds/marketplace.dart' show servicePhoto;
import '../../../ds/tokens.dart';
import '../../location/presentation/pick_location_screen.dart' show PickedPoint;
import '../../../core/network/api_client.dart';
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
  double? _lat;
  double? _lng;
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
      _lat = double.tryParse('${d['latitude'] ?? ''}');
      _lng = double.tryParse('${d['longitude'] ?? ''}');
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
        if (_lat != null && _lng != null) 'latitude': double.parse(_lat!.toStringAsFixed(6)),
        if (_lat != null && _lng != null) 'longitude': double.parse(_lng!.toStringAsFixed(6)),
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

  Future<void> _pickLocation() async {
    FocusScope.of(context).unfocus();
    final qp = {if (_lat != null) 'lat': '$_lat', if (_lng != null) 'lng': '$_lng'};
    final res = await context.push<PickedPoint>(Uri(path: '/pick-location', queryParameters: qp.isEmpty ? null : qp).toString());
    if (res != null) setState(() {
      _lat = res.lat;
      _lng = res.lng;
    });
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
    final picked = await showModalBottomSheet<ServiceModel>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: QColors.light.surface50,
      builder: (_) => _ServicePicker(services: services),
    );
    if (picked == null || !mounted) return;
    final int selectedServiceId = picked.id;
    final priceCtrl = TextEditingController();
    final descriptionCtrl = TextEditingController();
    final experienceCtrl = TextEditingController();
    var pricingType = 'on_request';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          // Scrolls when the keyboard leaves too little room.
          scrollable: true,
          title: Text(picked.localizedName(Localizations.localeOf(context).languageCode)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: pricingType,
                isExpanded: true,
                decoration: InputDecoration(labelText: context.l10n.price),
                items: [
                  DropdownMenuItem(value: 'fixed', child: Text(context.l10n.priceFixed, overflow: TextOverflow.ellipsis)),
                  DropdownMenuItem(value: 'on_request', child: Text(context.l10n.priceNegotiable, overflow: TextOverflow.ellipsis)),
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
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.add)),
          ],
        ),
      ),
    );
    if (ok == true) {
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
    final rawPrice = double.tryParse('${service['price'] ?? ''}');
    final priceCtrl = TextEditingController(
      text: rawPrice == null || rawPrice == 0 ? '' : (rawPrice == rawPrice.roundToDouble() ? rawPrice.toStringAsFixed(0) : '$rawPrice'),
    );
    final descriptionCtrl = TextEditingController(text: service['description']?.toString() ?? '');
    final experienceCtrl = TextEditingController(text: service['experience_years']?.toString() ?? '');
    var pricingType = service['pricing_type']?.toString() ?? 'fixed';
    var unit = service['price_unit']?.toString() ?? _defaultPriceUnit;
    final updated = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          // Scrolls when the keyboard leaves too little room.
          scrollable: true,
          title: Text(service['service_name']?.toString() ?? context.l10n.service),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: pricingType,
                isExpanded: true,
                decoration: InputDecoration(labelText: context.l10n.price),
                items: [
                  DropdownMenuItem(value: 'fixed', child: Text(context.l10n.priceFixed, overflow: TextOverflow.ellipsis)),
                  DropdownMenuItem(value: 'on_request', child: Text(context.l10n.priceNegotiable, overflow: TextOverflow.ellipsis)),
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
                isExpanded: true,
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
            FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(context.l10n.save)),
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
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(context.l10n.delete)),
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
    final l10n = context.l10n;
    final c = QColors.light;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileProviderProfile)),
      body: _loading
          ? const LoadingView()
          : ListView(
              padding: const EdgeInsets.fromLTRB(QSpace.page, 8, QSpace.page, 28),
              children: [
                _Section(title: l10n.basics, subtitle: l10n.basicsHint),
                const SizedBox(height: 12),
                TextField(controller: _name, decoration: InputDecoration(labelText: l10n.displayName)),
                const SizedBox(height: 12),
                TextField(controller: _desc, minLines: 3, maxLines: 6, decoration: InputDecoration(labelText: l10n.aboutMe, hintText: l10n.aboutMeHint, alignLabelWithHint: true)),
                const SizedBox(height: 12),
                TextField(controller: _exp, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: l10n.experienceYearsLabel)),
                const SizedBox(height: 12),
                TextField(controller: _city, decoration: InputDecoration(labelText: l10n.settingsCity, prefixIcon: const Icon(LucideIcons.building2))),

                const SizedBox(height: 24),
                _Section(title: l10n.workAddress, subtitle: l10n.workAddressHint),
                const SizedBox(height: 12),
                TextField(controller: _address, decoration: InputDecoration(labelText: l10n.exactAddress, prefixIcon: const Icon(LucideIcons.mapPin))),
                const SizedBox(height: 10),
                QCard(
                  onTap: _pickLocation,
                  padding: const EdgeInsets.all(14),
                  color: _lat != null ? c.brandTint : null,
                  child: Row(children: [
                    Icon(_lat != null ? LucideIcons.mapPinCheck : LucideIcons.map, color: c.brand),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(_lat != null ? l10n.pointOnMapSet : l10n.pickOnMap, style: QType.titleS),
                        const SizedBox(height: 2),
                        Text(_lat != null ? l10n.pointOnMapChange : l10n.pointOnMapWhy, style: QType.caption.copyWith(color: c.inkMuted)),
                      ]),
                    ),
                    Icon(LucideIcons.chevronRight, color: c.inkSubtle),
                  ]),
                ),

                const SizedBox(height: 16),
                QCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: SwitchListTile(
                    value: _available,
                    onChanged: (v) => setState(() => _available = v),
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.acceptingOrdersToggle, style: QType.titleS),
                    subtitle: Text(_available ? l10n.acceptingOrdersOn : l10n.acceptingOrdersOff, style: QType.caption.copyWith(color: c.inkMuted)),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2)) : Text(l10n.save),
                ),

                const SizedBox(height: 32),
                _Section(title: l10n.servicesAndPrices, subtitle: l10n.servicesAndPricesHint),
                const SizedBox(height: 12),
                LayoutBuilder(builder: (context, box) {
                  final w = (box.maxWidth - 12) / 2;
                  final lang = Localizations.localeOf(context).languageCode;
                  final catalog = {for (final c in ref.watch(servicesProvider(null)).valueOrNull ?? const <ServiceModel>[]) c.id: c};
                  return Wrap(spacing: 12, runSpacing: 12, children: [
                    for (final s in _myServices)
                      SizedBox(
                        width: w,
                        child: _MyServiceCard(
                          data: s,
                          name: catalog[s['service']]?.localizedName(lang) ?? '${s['service_name'] ?? ''}',
                          onToggle: (v) => _toggleService(s, v),
                          onEdit: () => _editService(s),
                          onDelete: () => _deleteService(s['id'] as int),
                        ),
                      ),
                    SizedBox(width: w, child: _AddServiceCard(onTap: _addService, first: _myServices.isEmpty)),
                  ]);
                }),

                const SizedBox(height: 32),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: _Section(title: l10n.portfolio, subtitle: l10n.portfolioHint)),
                  IconButton.filledTonal(onPressed: _addPortfolioPhotos, icon: const Icon(LucideIcons.imagePlus), tooltip: l10n.photo),
                ]),
                const SizedBox(height: 10),
                if (_portfolio.isEmpty)
                  Text(l10n.portfolioEmpty, style: QType.body.copyWith(color: c.inkMuted))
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
                          QPhoto(source: item['image']?.toString() ?? '', width: 150, height: 116, radius: 12),
                          Positioned(right: 5, top: 5, child: QGlassButton(
                            onPressed: () => _deletePortfolioItem(item['id'] as int),
                            icon: LucideIcons.trash2,
                            tooltip: l10n.deletePhoto,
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

/// One of the pro's own offers: photo, name, price, on/off and actions.
class _MyServiceCard extends StatelessWidget {
  const _MyServiceCard({required this.data, required this.name, required this.onToggle, required this.onEdit, required this.onDelete});
  final Map<String, dynamic> data;
  final String name;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = QColors.light;
    final active = data['is_active'] == true;
    final price = double.tryParse('${data['price'] ?? 0}') ?? 0;
    final priceText = data['pricing_type'] == 'fixed' && price > 0 ? formatPrice(price) : l10n.priceNegotiable;
    return Opacity(
      opacity: active ? 1 : 0.6,
      child: QCard(
        padding: EdgeInsets.zero,
        onTap: onEdit,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Stack(children: [
            QPhoto(source: Photos.forText(['${data['service_name'] ?? ''}', name, '${data['category_name'] ?? ''}']), height: 92, width: double.infinity, radius: 0),
            Positioned(
              right: 4,
              top: 4,
              child: PopupMenuButton<String>(
                tooltip: l10n.edit,
                icon: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(color: Color(0xF2FFFFFF), shape: BoxShape.circle),
                  child: Icon(LucideIcons.ellipsisVertical, size: 18, color: c.ink),
                ),
                onSelected: (v) => v == 'edit' ? onEdit() : onDelete(),
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
                  PopupMenuItem(value: 'delete', child: Text(l10n.delete, style: TextStyle(color: c.danger))),
                ],
              ),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: QType.titleS.copyWith(fontSize: 14)),
              const SizedBox(height: 4),
              Text(priceText, maxLines: 1, overflow: TextOverflow.ellipsis, style: QType.label.copyWith(color: c.brand)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 4, 4),
            child: Row(children: [
              Expanded(
                child: Text(active ? l10n.serviceShown : l10n.serviceHidden, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: QType.caption.copyWith(color: c.inkMuted)),
              ),
              Transform.scale(
                scale: 0.8,
                child: Switch(value: active, onChanged: onToggle),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _AddServiceCard extends StatelessWidget {
  const _AddServiceCard({required this.onTap, required this.first});
  final VoidCallback onTap;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final c = QColors.light;
    return QCard(
      onTap: onTap,
      shadow: false,
      color: c.brandTint,
      border: false,
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        height: 150,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: c.surface0, shape: BoxShape.circle),
            child: Icon(LucideIcons.plus, color: c.brand),
          ),
          const SizedBox(height: 10),
          Text(first ? context.l10n.addFirstService : context.l10n.addService,
              textAlign: TextAlign.center, maxLines: 2, style: QType.titleS.copyWith(color: c.forest)),
        ]),
      ),
    );
  }
}

/// Bottom sheet with the catalogue as photo cards, filterable by category
/// and text. Pops the chosen [ServiceModel].
class _ServicePicker extends StatefulWidget {
  const _ServicePicker({required this.services});
  final List<ServiceModel> services;
  @override
  State<_ServicePicker> createState() => _ServicePickerState();
}

class _ServicePickerState extends State<_ServicePicker> {
  String _query = '';
  String? _category;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = QColors.light;
    final lang = Localizations.localeOf(context).languageCode;
    final categories = <String>{for (final s in widget.services) s.categoryName}.toList();
    final q = _query.toLowerCase();
    final list = widget.services.where((s) {
      if (_category != null && s.categoryName != _category) return false;
      if (q.isEmpty) return true;
      return s.localizedName(lang).toLowerCase().contains(q) || s.name.toLowerCase().contains(q) || s.categoryName.toLowerCase().contains(q);
    }).toList();
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.88,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(QSpace.page, 0, QSpace.page, 12),
          child: Text(l10n.chooseService, style: QType.titleL),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: QSpace.page),
          child: QSearchField(hint: l10n.searchServiceHint, onChanged: (v) => setState(() => _query = v.trim())),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: QSpace.page),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(label: Text(l10n.allCategories), selected: _category == null, onSelected: (_) => setState(() => _category = null)),
              ),
              for (final cat in categories)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(label: Text(cat), selected: _category == cat, onSelected: (_) => setState(() => _category = cat)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: list.isEmpty
              ? QMessage(icon: LucideIcons.searchX, title: l10n.nothingFound, compact: true)
              : GridView.builder(
                  padding: EdgeInsets.fromLTRB(QSpace.page, 8, QSpace.page, 24 + MediaQuery.paddingOf(context).bottom),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 92 + 20 + MediaQuery.textScalerOf(context).scale(14) * 1.3 * 2 + MediaQuery.textScalerOf(context).scale(12) * 1.4 + 8,
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final s = list[i];
                    return QCard(
                      padding: EdgeInsets.zero,
                      onTap: () => Navigator.pop(context, s),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        QPhoto(source: servicePhoto(s), height: 92, width: double.infinity, radius: 0),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                          child: Text(s.localizedName(lang), maxLines: 2, overflow: TextOverflow.ellipsis, style: QType.titleS.copyWith(fontSize: 14)),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 2, 10, 0),
                          child: Text(s.categoryName, maxLines: 1, overflow: TextOverflow.ellipsis, style: QType.caption.copyWith(color: c.inkMuted)),
                        ),
                      ]),
                    );
                  },
                ),
        ),
      ]),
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
      Text(title, style: QType.titleM),
      const SizedBox(height: 4),
      Text(subtitle, style: QType.body.copyWith(color: QColors.light.inkMuted)),
    ]);
  }
}
