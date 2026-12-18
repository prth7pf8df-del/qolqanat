import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../data/home_repository.dart';

class MyHomeScreen extends ConsumerWidget {
  const MyHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final propsAsync = ref.watch(propertiesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Мой дом')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createProperty(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Объект'),
      ),
      body: propsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: friendlyApiError(e), onRetry: () => ref.invalidate(propertiesProvider)),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyView(icon: Icons.home_work_outlined, title: 'Нет объектов', subtitle: 'Добавьте квартиру или дом, чтобы вести паспорт жилья, технику и напоминания.');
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
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Новый объект'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Название (напр. Моя квартира)')),
        const SizedBox(height: 10),
        TextField(controller: address, decoration: const InputDecoration(labelText: 'Адрес')),
        const SizedBox(height: 10),
        TextField(controller: area, decoration: const InputDecoration(labelText: 'Площадь, м²'), keyboardType: TextInputType.number),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx,false), child: const Text('Отмена')), ElevatedButton(onPressed: () => Navigator.pop(ctx,true), child: const Text('Сохранить'))],
    ));
    if (ok != true) return;
    try {
      await ref.read(homeRepositoryProvider).createProperty({
        'name': name.text.trim().isEmpty ? 'Мой дом' : name.text.trim(),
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
            const Icon(Icons.home_rounded, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(child: Text(p['name'] ?? 'Объект', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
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
                if (p['area_sqm'] != null) '${p['area_sqm']} м²',
                if (p['rooms'] != null) '${p['rooms']} комн.',
                if (p['construction_year'] != null) 'Год постройки: ${p['construction_year']}',
              ].join(' · '),
              style: const TextStyle(color: AppColors.muted),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _pill('${equipment.length} техники'),
            _pill('${records.length} записей'),
            _pill('${reminders.length} напоминаний'),
          ]),
          const SizedBox(height: 10),
          Wrap(spacing: 8, children: [
            OutlinedButton.icon(onPressed: () => _addEquipment(context, ref, p['id'] as int), icon: const Icon(Icons.add), label: const Text('Техника')),
            OutlinedButton.icon(onPressed: () => _addReminder(context, ref, p['id'] as int), icon: const Icon(Icons.alarm_add), label: const Text('Напоминание')),
            OutlinedButton.icon(onPressed: () => _addRecord(context, ref, p['id'] as int), icon: const Icon(Icons.build_outlined), label: const Text('Запись')),
          ]),
          if (equipment.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text('Техника и гарантии', style: TextStyle(fontWeight: FontWeight.w700)),
            ...equipment.map((item) {
              final m = (item as Map).cast<String, dynamic>();
              final brand = [m['brand'], m['model']]
                  .where((value) => value != null && value.toString().trim().isNotEmpty)
                  .join(' · ');
              final warranty = (m['warranty_until'] ?? '').toString();
              final photo = (m['photo'] ?? '').toString();
              final subtitleParts = [
                if (brand.isNotEmpty) brand,
                if (warranty.isNotEmpty) 'Гарантия до $warranty',
              ];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: photo.isEmpty
                    ? const Icon(Icons.kitchen_outlined, color: AppColors.primary)
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(photo, width: 48, height: 48, fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(Icons.kitchen_outlined, color: AppColors.primary)),
                      ),
                title: Text(m['name']?.toString() ?? 'Техника'),
                subtitle: Text(subtitleParts.isEmpty
                    ? 'Гарантия не указана'
                    : subtitleParts.join(' · ')),
              );
            }),
          ],
          if (records.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text('История обслуживания', style: TextStyle(fontWeight: FontWeight.w700)),
            ...records.map((record) {
              final m = (record as Map).cast<String, dynamic>();
              final cost = m['cost'] == null ? '' : formatPrice(m['cost']);
              final date = (m['performed_at'] ?? '').toString();
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.build_outlined, color: AppColors.primary),
                title: Text(m['title']?.toString() ?? 'Обслуживание'),
                subtitle: Text([date, cost].where((value) => value.isNotEmpty).join(' · ')),
                isThreeLine: (m['description'] ?? '').toString().isNotEmpty,
                dense: true,
              );
            }),
          ],
          if (reminders.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text('Ближайшие напоминания', style: TextStyle(fontWeight: FontWeight.w600)),
            ...reminders.take(3).map((r) {
              final m = (r as Map).cast<String, dynamic>();
              return ListTile(contentPadding: EdgeInsets.zero, dense: true, leading: Icon(Icons.notifications_active_outlined, color: m['status'] == 'done' ? AppColors.muted : AppColors.accent), title: Text(m['title'] ?? ''), subtitle: Text('Срок: ${m['due_date'] ?? ''}'));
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
      title: const Text('Добавить технику'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Название (напр. Кондиционер)')),
        const SizedBox(height: 10),
        TextField(controller: brand, decoration: const InputDecoration(labelText: 'Бренд/модель')),
      ]),
      actions: [TextButton(onPressed: ()=>Navigator.pop(ctx,false), child: const Text('Отмена')), ElevatedButton(onPressed: ()=>Navigator.pop(ctx,true), child: const Text('Сохранить'))],
    ));
    if (ok != true) return;
    try { await ref.read(homeRepositoryProvider).createEquipment({'property': propertyId, 'name': name.text.trim(), 'brand': brand.text.trim()}); ref.invalidate(propertiesProvider); } catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e)))); }
  }

  Future<void> _addReminder(BuildContext context, WidgetRef ref, int propertyId) async {
    final title = TextEditingController();
    DateTime date = DateTime.now().add(const Duration(days: 30));
    final ok = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setS) => AlertDialog(
      title: const Text('Напоминание'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: title, decoration: const InputDecoration(labelText: 'Что сделать')),
        const SizedBox(height: 10),
        OutlinedButton(onPressed: () async { final picked = await showDatePicker(context: ctx, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 3650)), initialDate: date); if (picked!=null) setS(()=>date=picked); }, child: Text('Срок: ${date.year}-${date.month.toString().padLeft(2,'0')}-${date.day.toString().padLeft(2,'0')}')),
      ]),
      actions: [TextButton(onPressed: ()=>Navigator.pop(ctx,false), child: const Text('Отмена')), ElevatedButton(onPressed: ()=>Navigator.pop(ctx,true), child: const Text('Сохранить'))],
    )));
    if (ok != true) return;
    try { await ref.read(homeRepositoryProvider).createReminder({'property': propertyId, 'title': title.text.trim(), 'due_date': '${date.year}-${date.month.toString().padLeft(2,'0')}-${date.day.toString().padLeft(2,'0')}'}); ref.invalidate(propertiesProvider); } catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e)))); }
  }

  Future<void> _addRecord(BuildContext context, WidgetRef ref, int propertyId) async {
    final title = TextEditingController(); final desc = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Запись обслуживания'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: title, decoration: const InputDecoration(labelText: 'Работа (напр. Чистка кондиционера)')),
        const SizedBox(height: 10),
        TextField(controller: desc, decoration: const InputDecoration(labelText: 'Описание')),
      ]),
      actions: [TextButton(onPressed: ()=>Navigator.pop(ctx,false), child: const Text('Отмена')), ElevatedButton(onPressed: ()=>Navigator.pop(ctx,true), child: const Text('Сохранить'))],
    ));
    if (ok != true) return;
    try { await ref.read(homeRepositoryProvider).createMaintenanceRecord({'property': propertyId, 'title': title.text.trim(), 'description': desc.text.trim(), 'service_category': 'home'}); ref.invalidate(propertiesProvider); } catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e)))); }
  }
}
