import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createProperty(context, ref),
        icon: const Icon(LucideIcons.plus),
        label: Text(context.l10n.property),
      ),
      body: propsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: friendlyApiError(e), onRetry: () => ref.invalidate(propertiesProvider)),
        data: (items) {
          if (items.isEmpty) {
            return EmptyView(icon: LucideIcons.house, title: context.l10n.noProperties, subtitle: context.l10n.noPropertiesHint);
          }
          return RefreshIndicator(
            onRefresh: () async { ref.invalidate(propertiesProvider); },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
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
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text(context.l10n.newProperty),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: InputDecoration(labelText: context.l10n.propertyNameHint)),
        const SizedBox(height: 10),
        TextField(controller: address, decoration: InputDecoration(labelText: context.l10n.address)),
        const SizedBox(height: 10),
        TextField(controller: area, decoration: InputDecoration(labelText: context.l10n.areaSqmComma), keyboardType: TextInputType.number),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx,false), child: Text(context.l10n.cancel)), ElevatedButton(onPressed: () => Navigator.pop(ctx,true), child: Text(context.l10n.save))],
    ));
    if (ok != true) return;
    try {
      await ref.read(homeRepositoryProvider).createProperty({
        'name': name.text.trim().isEmpty ? defaultName : name.text.trim(),
        'address': address.text.trim(),
        'property_type': 'apartment',
        if (area.text.trim().isNotEmpty) 'area_sqm': double.tryParse(area.text.trim()),
      });
      ref.invalidate(propertiesProvider);
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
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
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(LucideIcons.house, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(child: Text(p['name'] ?? context.l10n.property, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
          ]),
          if (propertyPhoto.isNotEmpty) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                propertyPhoto,
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ],
          if ((p['address'] ?? '').toString().isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(p['address'].toString(), style: const TextStyle(color: AppColors.muted))),
          if (p['area_sqm'] != null || p['rooms'] != null || p['construction_year'] != null) ...[
            const SizedBox(height: 8),
            Text(
              [
                if (p['area_sqm'] != null) context.l10n.areaValue('${p['area_sqm']}'),
                if (p['rooms'] != null) context.l10n.roomsValue('${p['rooms']}'),
                if (p['construction_year'] != null) context.l10n.builtYear('${p['construction_year']}'),
              ].join(' · '),
              style: const TextStyle(color: AppColors.muted),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _pill(context.l10n.equipmentCount(equipment.length)),
            _pill(context.l10n.recordsCount(records.length)),
            _pill(context.l10n.remindersCount(reminders.length)),
          ]),
          const SizedBox(height: 10),
          Wrap(spacing: 8, children: [
            OutlinedButton.icon(onPressed: () => _addEquipment(context, ref, p['id'] as int), icon: const Icon(LucideIcons.plus), label: Text(context.l10n.equipment)),
            OutlinedButton.icon(onPressed: () => _addReminder(context, ref, p['id'] as int), icon: const Icon(LucideIcons.alarmClockPlus), label: Text(context.l10n.reminder)),
            OutlinedButton.icon(onPressed: () => _addRecord(context, ref, p['id'] as int), icon: const Icon(LucideIcons.wrench), label: Text(context.l10n.record)),
          ]),
          if (equipment.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(context.l10n.equipmentAndWarranty, style: const TextStyle(fontWeight: FontWeight.w700)),
            ...equipment.map((item) {
              final m = (item as Map).cast<String, dynamic>();
              final brand = [m['brand'], m['model']]
                  .where((value) => value != null && value.toString().trim().isNotEmpty)
                  .join(' · ');
              final warranty = (m['warranty_until'] ?? '').toString();
              final photo = (m['photo'] ?? '').toString();
              final subtitleParts = [
                if (brand.isNotEmpty) brand,
                if (warranty.isNotEmpty) context.l10n.warrantyUntil(warranty),
              ];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: photo.isEmpty
                    ? const Icon(LucideIcons.refrigerator, color: AppColors.primary)
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(photo, width: 48, height: 48, fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(LucideIcons.refrigerator, color: AppColors.primary)),
                      ),
                title: Text(m['name']?.toString() ?? context.l10n.equipment),
                subtitle: Text(subtitleParts.isEmpty
                    ? context.l10n.warrantyNotSpecified
                    : subtitleParts.join(' · ')),
              );
            }),
          ],
          if (records.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(context.l10n.maintenanceHistory, style: const TextStyle(fontWeight: FontWeight.w700)),
            ...records.map((record) {
              final m = (record as Map).cast<String, dynamic>();
              final cost = m['cost'] == null ? '' : formatPrice(m['cost']);
              final date = (m['performed_at'] ?? '').toString();
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(LucideIcons.wrench, color: AppColors.primary),
                title: Text(m['title']?.toString() ?? context.l10n.maintenance),
                subtitle: Text([date, cost].where((value) => value.isNotEmpty).join(' · ')),
                isThreeLine: (m['description'] ?? '').toString().isNotEmpty,
                dense: true,
              );
            }),
          ],
          if (reminders.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(context.l10n.upcomingReminders, style: const TextStyle(fontWeight: FontWeight.w600)),
            ...reminders.take(3).map((r) {
              final m = (r as Map).cast<String, dynamic>();
              return ListTile(contentPadding: EdgeInsets.zero, dense: true, leading: Icon(LucideIcons.bellRing, color: m['status'] == 'done' ? AppColors.muted : AppColors.accent), title: Text(m['title'] ?? ''), subtitle: Text(context.l10n.dueDate('${m['due_date'] ?? ''}')));
            }),
          ],
        ]),
      ),
    );
  }

  Widget _pill(String t) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(20)), child: Text(t, style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600)));

  Future<void> _addEquipment(BuildContext context, WidgetRef ref, int propertyId) async {
    final name = TextEditingController(); final brand = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text(context.l10n.addEquipment),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: InputDecoration(labelText: context.l10n.equipmentNameHint)),
        const SizedBox(height: 10),
        TextField(controller: brand, decoration: InputDecoration(labelText: context.l10n.brandModel)),
      ]),
      actions: [TextButton(onPressed: ()=>Navigator.pop(ctx,false), child: Text(context.l10n.cancel)), ElevatedButton(onPressed: ()=>Navigator.pop(ctx,true), child: Text(context.l10n.save))],
    ));
    if (ok != true) return;
    try { await ref.read(homeRepositoryProvider).createEquipment({'property': propertyId, 'name': name.text.trim(), 'brand': brand.text.trim()}); ref.invalidate(propertiesProvider); } catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e)))); }
  }

  Future<void> _addReminder(BuildContext context, WidgetRef ref, int propertyId) async {
    final title = TextEditingController();
    DateTime date = DateTime.now().add(const Duration(days: 30));
    final ok = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setS) => AlertDialog(
      title: Text(context.l10n.reminder),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: title, decoration: InputDecoration(labelText: context.l10n.whatToDo)),
        const SizedBox(height: 10),
        OutlinedButton(onPressed: () async { final picked = await showDatePicker(context: ctx, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 3650)), initialDate: date); if (picked!=null) setS(()=>date=picked); }, child: Text(context.l10n.dueDate('${date.year}-${date.month.toString().padLeft(2,'0')}-${date.day.toString().padLeft(2,'0')}'))),
      ]),
      actions: [TextButton(onPressed: ()=>Navigator.pop(ctx,false), child: Text(context.l10n.cancel)), ElevatedButton(onPressed: ()=>Navigator.pop(ctx,true), child: Text(context.l10n.save))],
    )));
    if (ok != true) return;
    try { await ref.read(homeRepositoryProvider).createReminder({'property': propertyId, 'title': title.text.trim(), 'due_date': '${date.year}-${date.month.toString().padLeft(2,'0')}-${date.day.toString().padLeft(2,'0')}'}); ref.invalidate(propertiesProvider); } catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e)))); }
  }

  Future<void> _addRecord(BuildContext context, WidgetRef ref, int propertyId) async {
    final title = TextEditingController(); final desc = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text(context.l10n.maintenanceRecord),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: title, decoration: InputDecoration(labelText: context.l10n.maintenanceWorkHint)),
        const SizedBox(height: 10),
        TextField(controller: desc, decoration: InputDecoration(labelText: context.l10n.description)),
      ]),
      actions: [TextButton(onPressed: ()=>Navigator.pop(ctx,false), child: Text(context.l10n.cancel)), ElevatedButton(onPressed: ()=>Navigator.pop(ctx,true), child: Text(context.l10n.save))],
    ));
    if (ok != true) return;
    try { await ref.read(homeRepositoryProvider).createMaintenanceRecord({'property': propertyId, 'title': title.text.trim(), 'description': desc.text.trim(), 'service_category': 'home'}); ref.invalidate(propertiesProvider); } catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e)))); }
  }
}
