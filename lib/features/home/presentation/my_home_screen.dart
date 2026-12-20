import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../ds/components.dart';
import '../../../ds/tokens.dart';
import '../../../core/widgets/common_widgets.dart';
import '../data/home_repository.dart';
import '../../../l10n/l10n.dart';

class MyHomeScreen extends ConsumerWidget {
  const MyHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final propsAsync = ref.watch(propertiesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.profileMyHome)),
      floatingActionButton: (propsAsync.valueOrNull?.isNotEmpty ?? false)
          ? FloatingActionButton.extended(
              onPressed: () => _createProperty(context, ref),
              backgroundColor: QColors.light.brand,
              foregroundColor: Colors.white,
              icon: const Icon(LucideIcons.plus),
              label: Text(context.l10n.newProperty),
            )
          : null,
      body: propsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: friendlyApiError(e),
          onRetry: () => ref.invalidate(propertiesProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return EmptyView(
              icon: LucideIcons.house,
              title: context.l10n.noProperties,
              subtitle: context.l10n.noPropertiesHint,
              action: FilledButton.icon(
                onPressed: () => _createProperty(context, ref),
                icon: const Icon(LucideIcons.plus, size: 18),
                label: Text(context.l10n.newProperty),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(propertiesProvider);
            },
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(
                QSpace.page,
                12,
                QSpace.page,
                96,
              ),
              itemCount: items.length,
              itemBuilder: (context, i) => _PropertyCard(p: items[i]),
            ),
          );
        },
      ),
    );
  }

  Future<void> _createProperty(BuildContext context, WidgetRef ref) async {
    final name = TextEditingController();
    final address = TextEditingController();
    final area = TextEditingController();
    final defaultName = context.l10n.profileMyHome;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        // Scrolls when the keyboard leaves too little room.
        scrollable: true,
        title: Text(context.l10n.newProperty),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(
                labelText: context.l10n.propertyNameHint,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: address,
              decoration: InputDecoration(labelText: context.l10n.address),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: area,
              decoration: InputDecoration(labelText: context.l10n.areaSqmComma),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(homeRepositoryProvider).createProperty({
        'name': name.text.trim().isEmpty ? defaultName : name.text.trim(),
        'address': address.text.trim(),
        'property_type': 'apartment',
        if (area.text.trim().isNotEmpty)
          'area_sqm': double.tryParse(area.text.trim().replaceAll(',', '.')),
      });
      ref.invalidate(propertiesProvider);
    } catch (e) {
      if (context.mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    }
  }
}

class _PropertyCard extends ConsumerWidget {
  final Map<String, dynamic> p;
  const _PropertyCard({required this.p});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final equipment = (p['equipment'] as List? ?? []);
    final records = (p['maintenance_records'] as List? ?? []);
    final reminders = (p['reminders'] as List? ?? []);
    final propertyPhoto = (p['photo'] ?? '').toString();
    final l10n = context.l10n;
    final c = QColors.light;
    final id = p['id'] as int;
    final address = (p['address'] ?? '').toString();
    final facts = [
      if (p['area_sqm'] != null) l10n.areaValue('${p['area_sqm']}'),
      if (p['rooms'] != null) l10n.roomsValue('${p['rooms']}'),
      if (p['construction_year'] != null)
        l10n.builtYear('${p['construction_year']}'),
    ];

    Widget section(String title, List<Widget> rows) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(height: 24, color: c.line),
          Text(title, style: QType.titleS),
          const SizedBox(height: 4),
          ...rows,
        ],
      ),
    );

    Widget row(
      IconData icon,
      String title,
      String subtitle, {
      Widget? leading,
      Color? iconColor,
    }) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          leading ??
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c.brandTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: iconColor ?? c.brand),
              ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: QType.body.copyWith(fontWeight: FontWeight.w600),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: QType.caption.copyWith(color: c.inkMuted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: QCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(QRadius.md),
              ),
              child: SizedBox(
                height: propertyPhoto.isNotEmpty ? 150 : 96,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (propertyPhoto.isNotEmpty)
                      QPhoto(
                        source: propertyPhoto,
                        radius: 0,
                        overlay: true,
                        placeholderIcon: LucideIcons.house,
                      )
                    else
                      Container(color: c.forest),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 14,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (propertyPhoto.isEmpty) ...[
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0x26FFFFFF),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                LucideIcons.house,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  p['name']?.toString() ?? l10n.property,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: QType.titleM.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                                if (address.isNotEmpty)
                                  Text(
                                    address,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: QType.caption.copyWith(
                                      color: const Color(0xCCFFFFFF),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (facts.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Text(
                  facts.join(' · '),
                  style: QType.body.copyWith(color: c.inkMuted),
                ),
              ),
            // Counters
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  QBadge(
                    label: l10n.equipmentCount(equipment.length),
                    kind: QBadgeKind.neutral,
                    icon: LucideIcons.refrigerator,
                  ),
                  QBadge(
                    label: l10n.recordsCount(records.length),
                    kind: QBadgeKind.neutral,
                    icon: LucideIcons.wrench,
                  ),
                  QBadge(
                    label: l10n.remindersCount(reminders.length),
                    kind: QBadgeKind.neutral,
                    icon: LucideIcons.bell,
                  ),
                ],
              ),
            ),
            // Actions
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: Row(
                children: [
                  _QuickAction(
                    icon: LucideIcons.refrigerator,
                    label: l10n.equipment,
                    onTap: () => _addEquipment(context, ref, id),
                  ),
                  _QuickAction(
                    icon: LucideIcons.alarmClockPlus,
                    label: l10n.reminder,
                    onTap: () => _addReminder(context, ref, id),
                  ),
                  _QuickAction(
                    icon: LucideIcons.wrench,
                    label: l10n.record,
                    onTap: () => _addRecord(context, ref, id),
                  ),
                ],
              ),
            ),
            if (equipment.isNotEmpty)
              section(l10n.equipmentAndWarranty, [
                for (final item in equipment)
                  Builder(
                    builder: (context) {
                      final m = (item as Map).cast<String, dynamic>();
                      final brand = [m['brand'], m['model']]
                          .where(
                            (value) =>
                                value != null &&
                                value.toString().trim().isNotEmpty,
                          )
                          .join(' · ');
                      final warranty = (m['warranty_until'] ?? '').toString();
                      final photo = (m['photo'] ?? '').toString();
                      final parts = [
                        if (brand.isNotEmpty) brand,
                        if (warranty.isNotEmpty) l10n.warrantyUntil(warranty),
                      ];
                      return row(
                        LucideIcons.refrigerator,
                        m['name']?.toString() ?? l10n.equipment,
                        parts.isEmpty
                            ? l10n.warrantyNotSpecified
                            : parts.join(' · '),
                        leading: photo.isEmpty
                            ? null
                            : QPhoto(
                                source: photo,
                                width: 40,
                                height: 40,
                                radius: 12,
                                placeholderIcon: LucideIcons.refrigerator,
                              ),
                      );
                    },
                  ),
              ]),
            if (records.isNotEmpty)
              section(l10n.maintenanceHistory, [
                for (final record in records)
                  Builder(
                    builder: (context) {
                      final m = (record as Map).cast<String, dynamic>();
                      final cost = m['cost'] == null
                          ? ''
                          : formatPrice(m['cost']);
                      final date = (m['performed_at'] ?? '').toString();
                      return row(
                        LucideIcons.wrench,
                        m['title']?.toString() ?? l10n.maintenance,
                        [date, cost].where((v) => v.isNotEmpty).join(' · '),
                      );
                    },
                  ),
              ]),
            if (reminders.isNotEmpty)
              section(l10n.upcomingReminders, [
                for (final r in reminders.take(3))
                  Builder(
                    builder: (context) {
                      final m = (r as Map).cast<String, dynamic>();
                      return row(
                        LucideIcons.bellRing,
                        '${m['title'] ?? ''}',
                        l10n.dueDate('${m['due_date'] ?? ''}'),
                        iconColor: m['status'] == 'done'
                            ? c.inkSubtle
                            : c.accent,
                      );
                    },
                  ),
              ]),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _addEquipment(
    BuildContext context,
    WidgetRef ref,
    int propertyId,
  ) async {
    final name = TextEditingController();
    final brand = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        // Scrolls when the keyboard leaves too little room.
        scrollable: true,
        title: Text(context.l10n.addEquipment),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(
                labelText: context.l10n.equipmentNameHint,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: brand,
              decoration: InputDecoration(labelText: context.l10n.brandModel),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(homeRepositoryProvider).createEquipment({
        'property': propertyId,
        'name': name.text.trim(),
        'brand': brand.text.trim(),
      });
      ref.invalidate(propertiesProvider);
    } catch (e) {
      if (context.mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    }
  }

  Future<void> _addReminder(
    BuildContext context,
    WidgetRef ref,
    int propertyId,
  ) async {
    final title = TextEditingController();
    DateTime date = DateTime.now().add(const Duration(days: 30));
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          // Scrolls when the keyboard leaves too little room.
          scrollable: true,
          title: Text(context.l10n.reminder),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: InputDecoration(labelText: context.l10n.whatToDo),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                    initialDate: date,
                  );
                  if (picked != null) setS(() => date = picked);
                },
                child: Text(
                  context.l10n.dueDate(
                    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(context.l10n.save),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(homeRepositoryProvider).createReminder({
        'property': propertyId,
        'title': title.text.trim(),
        'due_date':
            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      });
      ref.invalidate(propertiesProvider);
    } catch (e) {
      if (context.mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    }
  }

  Future<void> _addRecord(
    BuildContext context,
    WidgetRef ref,
    int propertyId,
  ) async {
    final title = TextEditingController();
    final desc = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        // Scrolls when the keyboard leaves too little room.
        scrollable: true,
        title: Text(context.l10n.maintenanceRecord),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: title,
              decoration: InputDecoration(
                labelText: context.l10n.maintenanceWorkHint,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: desc,
              decoration: InputDecoration(labelText: context.l10n.description),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(homeRepositoryProvider).createMaintenanceRecord({
        'property': propertyId,
        'title': title.text.trim(),
        'description': desc.text.trim(),
        'service_category': 'home',
      });
      ref.invalidate(propertiesProvider);
    } catch (e) {
      if (context.mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    }
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = QColors.light;
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(QRadius.sm),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: c.brandTint,
                    shape: BoxShape.circle,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(icon, size: 20, color: c.brand),
                      Positioned(
                        right: 6,
                        bottom: 6,
                        child: Icon(
                          LucideIcons.plus,
                          size: 11,
                          color: c.forest,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: QType.caption.copyWith(color: c.ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
