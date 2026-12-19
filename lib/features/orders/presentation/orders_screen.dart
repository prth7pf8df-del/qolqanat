import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../auth/data/auth_controller.dart';
import '../data/orders_repository.dart';
import '../../../l10n/l10n.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});
  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;
  static const _tabs = [
    'all',
    'pending',
    'accepted',
    'in_progress',
    'completed',
    'cancelled',
  ];

  static String _tabLabel(AppLocalizations l10n, String status) =>
      switch (status) {
        'pending' => l10n.filterPending,
        'accepted' => l10n.filterAccepted,
        'in_progress' => l10n.filterInProgress,
        'completed' => l10n.filterCompleted,
        'cancelled' => l10n.filterCancelled,
        _ => l10n.filterAll,
      };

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
        title: Text(isProvider ? context.l10n.customerOrders : context.l10n.myOrders),
        bottom: TabBar(
          controller: _tab,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: _tabs.map((t) => Tab(text: _tabLabel(context.l10n, t))).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: _tabs.map((t) {
          final key = '$roleKey:$t';
          final async = ref.watch(myOrdersProvider(key));
          return async.when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(message: friendlyApiError(e), onRetry: () => ref.invalidate(myOrdersProvider(key))),
            data: (orders) {
              if (orders.isEmpty) {
                return EmptyView(
                  icon: Icons.receipt_long_outlined,
                  title: context.l10n.ordersEmpty,
                  subtitle: isProvider
                      ? context.l10n.ordersEmptyProvider
                      : context.l10n.ordersEmptyCustomer,
                  action: !isProvider ? ElevatedButton(onPressed: () => context.go('/home'), child: Text(context.l10n.findService)) : null,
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
                              Expanded(child: Text(o.serviceName.isNotEmpty ? o.serviceName : context.l10n.orderNumber(o.id), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
                              StatusChip(status: o.status),
                            ]),
                            const SizedBox(height: 6),
                            Text(isProvider ? context.l10n.customerLabel(o.customerName) : context.l10n.providerLabel(o.providerName), style: const TextStyle(color: AppColors.muted)),
                            const SizedBox(height: 4),
                            Text(o.addressText.isNotEmpty ? o.addressText : context.l10n.addressNotSpecified, style: const TextStyle(color: AppColors.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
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
