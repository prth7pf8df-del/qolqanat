import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../ds/components.dart';
import '../../../l10n/l10n.dart';
import '../../auth/data/auth_controller.dart';
import '../../auth/presentation/guest_gate.dart';
import 'home_screen.dart';
import '../../map/presentation/map_screen.dart';
import '../../orders/presentation/orders_screen.dart';
import '../../chat/presentation/conversations_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../providers/presentation/provider_dashboard_screen.dart';

/// Selected bottom tab, so other screens (for example "See all pros" on
/// the home screen) can switch tabs without a route of their own.
final shellTabProvider = StateProvider<int>((ref) => 0);

/// Customer tab indexes.
abstract final class ShellTab {
  static const home = 0;
  static const search = 1;
  static const orders = 2;
  static const chats = 3;
  static const profile = 4;
}

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(authControllerProvider).user;
    final isGuest = user == null;
    final isProviderMode = user?.activeRole == 'provider';
    final index = ref.watch(shellTabProvider);

    final List<Widget> pages;
    final List<QNavItem> items;
    if (isProviderMode) {
      pages = const [
        ProviderDashboardScreen(),
        OrdersScreen(),
        ConversationsScreen(),
        ProfileScreen(),
      ];
      items = [
        QNavItem(icon: Icons.space_dashboard_outlined, activeIcon: Icons.space_dashboard_rounded, label: l10n.navWorkspace),
        QNavItem(icon: Icons.receipt_long_outlined, activeIcon: Icons.receipt_long_rounded, label: l10n.navOrders),
        QNavItem(icon: Icons.chat_bubble_outline, activeIcon: Icons.chat_bubble_rounded, label: l10n.navChats),
        QNavItem(icon: Icons.person_outline, activeIcon: Icons.person_rounded, label: l10n.navProfile),
      ];
    } else {
      pages = [
        const HomeScreen(),
        const MapScreen(),
        isGuest
            ? GuestGate(
                icon: Icons.receipt_long_outlined,
                appBarTitle: l10n.myOrders,
                title: l10n.guestOrdersTitle,
                message: l10n.guestOrdersMessage,
              )
            : const OrdersScreen(),
        isGuest
            ? GuestGate(
                icon: Icons.chat_bubble_outline,
                appBarTitle: l10n.messages,
                title: l10n.guestChatsTitle,
                message: l10n.guestChatsMessage,
              )
            : const ConversationsScreen(),
        const ProfileScreen(),
      ];
      items = [
        QNavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: l10n.navHome),
        QNavItem(icon: Icons.search_rounded, activeIcon: Icons.manage_search_rounded, label: l10n.navSearch),
        QNavItem(icon: Icons.receipt_long_outlined, activeIcon: Icons.receipt_long_rounded, label: l10n.navOrders),
        QNavItem(icon: Icons.chat_bubble_outline, activeIcon: Icons.chat_bubble_rounded, label: l10n.navChats),
        QNavItem(icon: Icons.person_outline, activeIcon: Icons.person_rounded, label: l10n.navProfile),
      ];
    }

    final safeIndex = index >= pages.length ? 0 : index;

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOutCubic,
        child: IndexedStack(
          key: ValueKey((isProviderMode, isGuest)),
          index: safeIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: QNavBar(
        items: items,
        index: safeIndex,
        onTap: (i) => ref.read(shellTabProvider.notifier).state = i,
      ),
    );
  }
}
