import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../location/data/location_controller.dart';
import '../../../core/network/api_client.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../ds/components.dart';
import '../../../ds/tokens.dart';
import '../../catalog/data/catalog_repository.dart';
import 'package:go_router/go_router.dart';
import '../data/ai_repository.dart';
import '../../../l10n/l10n.dart';

class PriceEstimateScreen extends ConsumerStatefulWidget {
  const PriceEstimateScreen({super.key});
  @override
  ConsumerState<PriceEstimateScreen> createState() =>
      _PriceEstimateScreenState();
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
  void dispose() {
    _desc.dispose();
    _area.dispose();
    _qty.dispose();
    _hours.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _result = null;
    });
    try {
      final res = await ref.read(aiRepositoryProvider).createPriceEstimate({
        if (_categoryId != null) 'category_id': _categoryId,
        if (_serviceId != null) 'service_id': _serviceId,
        'description': _desc.text.trim(),
        if (_area.text.trim().isNotEmpty)
          'area_sqm': double.tryParse(_area.text.trim()),
        if (_qty.text.trim().isNotEmpty)
          'quantity': double.tryParse(_qty.text.trim()),
        if (_hours.text.trim().isNotEmpty)
          'estimated_hours': double.tryParse(_hours.text.trim()),
        'region': ref.read(locationControllerProvider).city.apiName,
      });
      setState(() => _result = res);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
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
        padding: const EdgeInsets.fromLTRB(QSpace.page, 12, QSpace.page, 24),
        children: [
          Text(context.l10n.smartPriceEstimate, style: QType.titleL),
          const SizedBox(height: 6),
          Text(
            context.l10n.priceEstimateIntro,
            style: QType.body.copyWith(color: QColors.light.inkMuted),
          ),
          const SizedBox(height: 16),
          QCard(
            onTap: () => context.push('/vision'),
            color: QColors.light.brandTint,
            border: false,
            shadow: false,
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Icon(LucideIcons.camera, color: QColors.light.forest),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(context.l10n.priceByPhoto, style: QType.titleS.copyWith(color: QColors.light.forest)),
                  const SizedBox(height: 2),
                  Text(context.l10n.priceByPhotoHint, style: QType.caption.copyWith(color: QColors.light.forest)),
                ]),
              ),
              Icon(LucideIcons.chevronRight, color: QColors.light.forest),
            ]),
          ),
          const SizedBox(height: 20),
          cats.when(
            // Top-level categories only: a parent's estimate already covers
            // the services of its subcategories.
            data: (list) => DropdownButtonFormField<int>(
              initialValue: _categoryId,
              decoration: InputDecoration(labelText: context.l10n.category),
              isExpanded: true,
              items: list
                  .where((c) => c.parentId == null)
                  .map(
                    (c) => DropdownMenuItem(
                      value: c.id,
                      child: Text(c.name, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() {
                _categoryId = v;
                _serviceId = null;
              }),
            ),
            loading: () => const LinearProgressIndicator(),
            error: (e, _) =>
                Text(context.l10n.categoriesLoadError(friendlyApiError(e))),
          ),
          const SizedBox(height: 12),
          services.when(
            data: (all) {
              final cats = ref.watch(categoriesProvider).valueOrNull ?? const [];
              final ids = {
                ?_categoryId,
                for (final c in cats)
                  if (c.parentId != null && c.parentId == _categoryId) c.id,
              };
              final list = _categoryId == null
                  ? all
                  : all.where((s) => ids.contains(s.categoryId)).toList();
              return DropdownButtonFormField<int>(
                key: ValueKey(_categoryId),
                initialValue: _serviceId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: context.l10n.serviceOptional,
                ),
                items: list
                    .map(
                      (s) => DropdownMenuItem(
                        value: s.id,
                        child: Text(
                          _categoryId == null
                              ? '${s.categoryName}: ${s.name}'
                              : s.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _serviceId = v),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _desc,
            minLines: 3,
            maxLines: 6,
            decoration: InputDecoration(
              labelText: context.l10n.taskDescription,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _area,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: context.l10n.areaSqm),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _qty,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: context.l10n.quantity),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _hours,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: context.l10n.hoursOptional),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _loading ? null : _submit,
            icon: _loading
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(LucideIcons.calculator, size: 18),
            label: Text(context.l10n.calculate),
          ),
          const SizedBox(height: 24),
          if (_result != null) PriceEstimateResult(result: _result!),
        ],
      ),
    );
  }
}

class PriceEstimateResult extends StatelessWidget {
  final Map<String, dynamic> result;
  const PriceEstimateResult({required this.result});
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = QColors.light;
    final factors = (result['factors'] as List? ?? []);
    Widget line(String k, String v) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(k, style: QType.body.copyWith(color: c.inkMuted)),
          ),
          const SizedBox(width: 12),
          Text(v, style: QType.titleS),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: c.forest,
            borderRadius: BorderRadius.circular(QRadius.lg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.preliminaryEstimate,
                style: QType.body.copyWith(color: const Color(0xCCFFFFFF)),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  '${formatPrice(result['min_price'])} – ${formatPrice(result['max_price'])}',
                  style: QType.display.copyWith(color: Colors.white),
                ),
              ),
              if (result['needs_inspection'] == true) ...[
                const SizedBox(height: 12),
                QBadge(
                  label: l10n.needsInspection,
                  kind: QBadgeKind.neutral,
                  icon: LucideIcons.search,
                  onDark: true,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        QCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              line(l10n.labor, formatPrice(result['labor_cost'])),
              Divider(height: 1, color: c.line),
              line(l10n.materials, formatPrice(result['materials_cost'])),
              Divider(height: 1, color: c.line),
              line(l10n.extraCosts, formatPrice(result['additional_costs'])),
              Divider(height: 1, color: c.line),
              line(
                l10n.basedOnOrders,
                '${result['based_on_orders_count'] ?? 0}',
              ),
              Divider(height: 1, color: c.line),
              line(
                l10n.basedOnOffers,
                '${result['based_on_providers_count'] ?? 0}',
              ),
            ],
          ),
        ),
        if (factors.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(l10n.factors, style: QType.titleS),
          for (final f in factors)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(LucideIcons.dot, size: 16, color: c.brand),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text('$f', style: QType.body.copyWith(color: c.ink)),
                  ),
                ],
              ),
            ),
        ],
        const SizedBox(height: 14),
        Text(
          l10n.estimateDisclaimer,
          style: QType.caption.copyWith(color: c.inkSubtle),
        ),
      ],
    );
  }
}
