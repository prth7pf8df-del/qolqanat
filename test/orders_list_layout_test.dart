import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qolqanat/core/storage/preferences.dart';
import 'package:qolqanat/core/theme/app_theme.dart';
import 'package:qolqanat/features/orders/data/orders_repository.dart';
import 'package:qolqanat/features/orders/presentation/orders_screen.dart';
import 'package:qolqanat/l10n/app_localizations.dart';

void main() {
  setUpAll(() async {
    final font = FontLoader('Onest')
      ..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Onest-Variable.ttf').readAsBytesSync())));
    await font.load();
  });
  // On a narrow Samsung the price and date line of an order card overflowed.
  for (final loc in ['ru', 'kk', 'en']) {
    for (final width in [320.0, 360.0]) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('orders list card fits ${width.toInt()}dp x$scale ($loc)', (t) async {
          SharedPreferences.setMockInitialValues({});
          FlutterSecureStorage.setMockInitialValues({});
          final prefs = await SharedPreferences.getInstance();
          t.view.physicalSize = Size(width * 2, 1520);
          t.view.devicePixelRatio = 2;
          addTearDown(t.view.reset);
          final orders = [
            for (final status in ['pending', 'accepted', 'in_progress', 'completed', 'cancelled'])
              OrderModel.fromJson({
                'id': 7,
                'status': status,
                'service_detail': {'name': 'Ремонт и обслуживание кондиционера'},
                'provider_detail': {'display_name': 'Айгерим Нурланова'},
                'price': 1250000,
                'created_at': '2026-09-28T23:58:00',
              }),
          ];
          await t.pumpWidget(ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              myOrdersProvider.overrideWith((ref, key) async => orders),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              locale: Locale(loc),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
              builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
              home: const OrdersScreen(),
            ),
          ));
          await t.pump(const Duration(milliseconds: 300));
          // Layout overflows are reported as errors and fail the test.
        });
      }
    }
  }
}
