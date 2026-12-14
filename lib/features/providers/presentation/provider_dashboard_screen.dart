import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../auth/data/auth_controller.dart';
import '../../orders/data/orders_repository.dart';

class ProviderDashboardScreen extends ConsumerWidget {
  const ProviderDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final ordersAsync = ref.watch(myOrdersProvider('provider:all'));
    final pendingAsync = ref.watch(myOrdersProvider('provider:pending'));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Панель специалиста'),
        actions: [IconButton(onPressed: () => context.push('/notifications'), icon: const Icon(Icons.notifications_none_rounded))],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(myOrdersProvider('provider:all'));
          ref.invalidate(myOrdersProvider('provider:pending'));
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Здравствуйте, ${user?.firstName.isNotEmpty == true ? user!.firstName : 'специалист'}!', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('Управляйте заявками и профилем в одном месте.', style: TextStyle(color: AppColors.muted)),
            const SizedBox(height: 16),
            ordersAsync.when(
              loading: () => const LoadingView(),
              error: (e, _) => ErrorView(message: e.toString(), onRetry: () { ref.invalidate(myOrdersProvider('provider:all')); ref.invalidate(myOrdersProvider('provider:pending')); }),
              data: (orders) {
                final pending = orders.where((o) => o.status == 'pending').length;
                final active = orders.where((o) => o.status == 'accepted' || o.status == 'in_progress').length;
                final completed = orders.where((o) => o.status == 'completed').length;
                final earnings = orders.where((o) => o.status == 'completed').fold<double>(0, (s, o) => s + o.price);
                return Column(children: [
                  Row(children: [
                    Expanded(child: _StatCard(label: 'Новые', value: '$pending', color: AppColors.accent)),
                    const SizedBox(width: 10),
                    Expanded(child: _StatCard(label: 'Активные', value: '$active', color: AppColors.primary)),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: _StatCard(label: 'Завершены', value: '$completed', color: AppColors.success)),
                    const SizedBox(width: 10),
                    Expanded(child: _StatCard(label: 'Заработок', value: formatPrice(earnings), color: const Color(0xFF3A8DDE))),
                  ]),
                ]);
              },
            ),
            const SizedBox(height: 20),
            Row(children: [
              const Expanded(child: Text('Новые заявки', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
              TextButton(onPressed: () => context.push('/edit-provider-profile'), child: const Text('Мой профиль')),
            ]),
            pendingAsync.when(
              loading: () => const LoadingView(),
              error: (e, _) => Text('Ошибка: $e'),
              data: (items) {
                if (items.isEmpty) return const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('Новых заявок пока нет.', style: TextStyle(color: AppColors.muted))));
                return Column(children: items.take(5).map((o) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [Expanded(child: Text(o.serviceName, style: const TextStyle(fontWeight: FontWeight.w700))), StatusChip(status: o.status)]),
                      const SizedBox(height: 6),
                      Text('Клиент: ${o.customerName}', style: const TextStyle(color: AppColors.muted)),
                      Text(o.addressText, style: const TextStyle(color: AppColors.muted)),
                      const SizedBox(height: 8),
                      Text(formatPrice(o.price), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      Row(children: [
                        Expanded(child: ElevatedButton(onPressed: () async {
                          try {
                            await ref.read(ordersRepositoryProvider).updateStatus(o.id, 'accepted');
                            ref.invalidate(myOrdersProvider('provider:all'));
                            ref.invalidate(myOrdersProvider('provider:pending'));
                          } catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e)))); }
                        }, child: const Text('Принять'))),
                        const SizedBox(width: 10),
                        Expanded(child: OutlinedButton(onPressed: () async {
                          try {
                            await ref.read(ordersRepositoryProvider).updateStatus(o.id, 'cancelled', note: 'Отклонено специалистом');
                            ref.invalidate(myOrdersProvider('provider:all'));
                            ref.invalidate(myOrdersProvider('provider:pending'));
                          } catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e)))); }
                        }, child: const Text('Отклонить'))),
                      ]),
                      const SizedBox(height: 6),
                      Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: () => context.push('/order/${o.id}'), child: const Text('Открыть заказ'))),
                    ]),
                  ),
                )).toList());
              },
            ),
            const SizedBox(height: 12),
            const Text('Совет', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Card(child: Padding(padding: EdgeInsets.all(14), child: Text('Заполните профиль и добавьте услуги с ценами — так клиенты быстрее выберут вас.', style: TextStyle(color: AppColors.muted, height: 1.4)))),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label; final String value; final Color color;
  const _StatCard({required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
        ]),
      ),
    );
  }
}
