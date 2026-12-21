import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../ds/components.dart';
import '../../../ds/marketplace.dart';
import '../../../ds/tokens.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../auth/data/auth_controller.dart';
import '../../home/presentation/app_shell.dart';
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
                // Scrollable so pull-to-refresh works on the empty screen too.
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(myOrdersProvider(key)),
                  child: LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: box.maxHeight),
                        child: EmptyView(
                  icon: LucideIcons.clipboardList,
                  title: context.l10n.ordersEmpty,
                  subtitle: isProvider
                      ? context.l10n.ordersEmptyProvider
                      : context.l10n.ordersEmptyCustomer,
                  action: !isProvider ? FilledButton(onPressed: () => ref.read(shellTabProvider.notifier).state = ShellTab.home, child: Text(context.l10n.findService)) : null,
                        ),
                      ),
                    ),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(myOrdersProvider(key)),
                child: ListView.separated(
                  padding: EdgeInsets.fromLTRB(QSpace.page, 16, QSpace.page, 24 + MediaQuery.paddingOf(context).bottom),
                  itemCount: orders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final o = orders[i];
                    const c = QColors.light;
                    return QCard(
                      onTap: () => context.push('/order/${o.id}').then((_) => ref.invalidate(myOrdersProvider(key))),
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          QPhoto(source: photoForTexts([o.serviceName]), width: 64, height: 64, radius: QRadius.sm + 2),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        o.serviceName.isNotEmpty ? o.serviceName : context.l10n.orderNumber(o.id),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: QType.titleS.copyWith(fontSize: 15),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(child: StatusChip(status: o.status)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isProvider ? context.l10n.customerLabel(o.customerName) : context.l10n.providerLabel(o.providerName),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: QType.caption.copyWith(color: c.inkMuted, fontSize: 12.5),
                                ),
                                const SizedBox(height: 10),
                                // Price and date share one line when they fit;
                                // on a narrow phone the date moves under the
                                // price instead of overflowing the card.
                                Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: [
                                    Text(formatPrice(o.price), style: QType.label.copyWith(color: c.forest)),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(LucideIcons.clock, size: 14, color: c.inkSubtle),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            formatDate(o.createdAt),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: QType.caption.copyWith(color: c.inkSubtle),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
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
