import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../auth/data/auth_controller.dart';
import '../data/orders_repository.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});
  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _tabs = const [
    ('all', 'Все'),
    ('pending', 'Ожидают'),
    ('accepted', 'Подтверждены'),
    ('in_progress', 'В работе'),
    ('completed', 'Завершены'),
    ('cancelled', 'Отменены'),
  ];

  @override
  void initState() { super.initState(); _tab = TabController(length: _tabs.length, vsync: this); }
  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final isProvider = user?.activeRole == 'provider';
    final roleKey = isProvider ? 'provider' : 'customer';

    return Scaffold(
      appBar: AppBar(
        title: Text(isProvider ? 'Заказы клиентов' : 'Мои заказы'),
        bottom: TabBar(
          controller: _tab,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: _tabs.map((t) => Tab(text: t.$2)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: _tabs.map((t) {
          final key = '$roleKey:${t.$1}';
          final async = ref.watch(myOrdersProvider(key));
          return async.when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(message: friendlyApiError(e), onRetry: () => ref.invalidate(myOrdersProvider(key))),
            data: (orders) {
              if (orders.isEmpty) {
                return EmptyView(
                  icon: Icons.receipt_long_outlined,
                  title: 'Заказов пока нет',
                  subtitle: isProvider
                      ? 'Когда клиент оформит заказ, он появится здесь.'
                      : 'Выберите услугу и оформите первый заказ.',
                  action: !isProvider ? ElevatedButton(onPressed: () => context.go('/home'), child: const Text('Найти услугу')) : null,
                );
              }
              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(myOrdersProvider(key)),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final o = orders[i];
                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => context.push('/order/${o.id}').then((_) => ref.invalidate(myOrdersProvider(key))),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Expanded(child: Text(o.serviceName.isNotEmpty ? o.serviceName : 'Заказ №${o.id}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
                              StatusChip(status: o.status),
                            ]),
                            const SizedBox(height: 6),
                            Text(isProvider ? 'Клиент: ${o.customerName}' : 'Специалист: ${o.providerName}', style: const TextStyle(color: AppColors.muted)),
                            const SizedBox(height: 4),
                            Text(o.addressText.isNotEmpty ? o.addressText : 'Адрес не указан', style: const TextStyle(color: AppColors.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 10),
                            Row(children: [
                              Text(formatPrice(o.price), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                              const Spacer(),
                              Text(formatDate(o.createdAt), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                            ]),
                          ]),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }
}
