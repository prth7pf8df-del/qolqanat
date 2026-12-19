import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/l10n/locale_controller.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_controller.dart';
import 'features/notifications/data/push_notification_service.dart';
import 'l10n/l10n.dart';

class QolqanatApp extends ConsumerStatefulWidget {
  const QolqanatApp({super.key});

  @override
  ConsumerState<QolqanatApp> createState() => _QolqanatAppState();
}

class _QolqanatAppState extends ConsumerState<QolqanatApp> {
  late final _router = ref.read(routerProvider);
  late final _pushNotifications = PushNotificationService(
    ref.read(apiClientProvider),
    _router,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_pushNotifications.initialize());
  }

  @override
  void dispose() {
    unawaited(_pushNotifications.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (previous?.isAuthenticated != next.isAuthenticated) {
        unawaited(_pushNotifications.setAuthenticated(next.isAuthenticated));
      }
    });
    final locale = ref.watch(localeControllerProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      routerConfig: _router,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // Light screens without an AppBar (login, register) need dark status
      // bar icons. Screens on a dark field (splash) set their own region,
      // which wins while they are shown.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: const Color(0xFFFAF8F4),
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
