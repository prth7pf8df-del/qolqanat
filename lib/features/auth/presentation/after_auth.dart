import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../home/presentation/app_shell.dart';
import '../data/auth_controller.dart';

/// Returns a callback that leaves the sign-in or sign-up screen once the
/// account is ready: back to the screen that asked for it, or to the
/// profile tab. Call it before awaiting sign-in, because the router may
/// close the screen on its own as soon as the session appears.
VoidCallback authExit(BuildContext context, WidgetRef ref, String? from) {
  final container = ProviderScope.containerOf(context, listen: false);
  final router = GoRouter.of(context);
  return () {
    final auth = container.read(authControllerProvider);
    if (!auth.isAuthenticated) return;
    if (from != null && from.startsWith('/') && !from.startsWith('/login') && !from.startsWith('/register')) {
      router.go(from);
      return;
    }
    final providerMode = auth.user?.activeRole == 'provider';
    container.read(shellTabProvider.notifier).state = providerMode ? 3 : ShellTab.profile;
    router.go('/home');
  };
}
