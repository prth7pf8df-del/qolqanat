import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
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

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  /// Tabs opened so far. A tab is built the first time it is opened, not
  /// at start-up, so launching the app doesn't load the map and every
  /// tab's data at once. Opened tabs stay alive and keep their scroll.
  final _opened = <int>{};
  (bool, bool)? _mode;

  @override
  Widget build(BuildContext context) {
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
        QNavItem(icon: LucideIcons.layoutDashboard, activeIcon: LucideIcons.layoutDashboard, label: l10n.navWorkspace),
        QNavItem(icon: LucideIcons.clipboardList, activeIcon: LucideIcons.clipboardList, label: l10n.navOrders),
        QNavItem(icon: LucideIcons.messageCircle, activeIcon: LucideIcons.messageCircle, label: l10n.navChats),
        QNavItem(icon: LucideIcons.userRound, activeIcon: LucideIcons.userRound, label: l10n.navProfile),
      ];
    } else {
      pages = [
        const HomeScreen(),
        const MapScreen(),
        isGuest
            ? GuestGate(
                icon: LucideIcons.clipboardList,
                appBarTitle: l10n.myOrders,
                title: l10n.guestOrdersTitle,
                message: l10n.guestOrdersMessage,
              )
            : const OrdersScreen(),
        isGuest
            ? GuestGate(
                icon: LucideIcons.messageCircle,
                appBarTitle: l10n.messages,
                title: l10n.guestChatsTitle,
                message: l10n.guestChatsMessage,
              )
            : const ConversationsScreen(),
        const ProfileScreen(),
      ];
      items = [
        QNavItem(icon: LucideIcons.house, activeIcon: LucideIcons.house, label: l10n.navHome),
        QNavItem(icon: LucideIcons.search, activeIcon: LucideIcons.search, label: l10n.navSearch),
        QNavItem(icon: LucideIcons.clipboardList, activeIcon: LucideIcons.clipboardList, label: l10n.navOrders),
        QNavItem(icon: LucideIcons.messageCircle, activeIcon: LucideIcons.messageCircle, label: l10n.navChats),
        QNavItem(icon: LucideIcons.userRound, activeIcon: LucideIcons.userRound, label: l10n.navProfile),
      ];
    }

    final safeIndex = index >= pages.length ? 0 : index;
    final mode = (isProviderMode, isGuest);
    if (mode != _mode) {
      _mode = mode;
      _opened.clear();
    }
    _opened.add(safeIndex);

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOutCubic,
        child: IndexedStack(
          key: ValueKey(mode),
          index: safeIndex,
          children: [
            for (var i = 0; i < pages.length; i++)
              _opened.contains(i) ? pages[i] : const SizedBox.shrink(),
          ],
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
