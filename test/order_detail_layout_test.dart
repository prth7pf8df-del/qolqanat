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
import 'package:qolqanat/features/orders/presentation/order_detail_screen.dart';
import 'package:qolqanat/l10n/app_localizations.dart';

void main() {
  setUpAll(() async {
    final font = FontLoader('Onest')
      ..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Onest-Variable.ttf').readAsBytesSync())));
    await font.load();
  });
  // A 360dp phone with 130% text, where «Ожидает подтверждения» overflowed.
  for (final loc in ['ru', 'kk', 'en']) {
    for (final status in ['pending', 'accepted', 'in_progress', 'completed']) {
      testWidgets('order detail header fits 360dp x1.3 ($loc, $status)', (t) async {
        SharedPreferences.setMockInitialValues({});
        FlutterSecureStorage.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        t.view.physicalSize = const Size(720, 1520);
        t.view.devicePixelRatio = 2;
        addTearDown(t.view.reset);
        final order = OrderModel.fromJson({
          'id': 5,
          'status': status,
          'service_detail': {'name': 'Генеральная уборка'},
          'provider_detail': {'full_name': 'Айгерим Нурланова'},
          'address_text': 'Алматы, ул. Абая 10',
          'price': 15000,
        });
        await t.pumpWidget(ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            orderDetailProvider(5).overrideWith((ref) async => order),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            locale: Locale(loc),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
            builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: const TextScaler.linear(1.3)), child: child!),
            home: const OrderDetailScreen(orderId: 5),
          ),
        ));
        await t.pump(const Duration(milliseconds: 300));
        // Layout overflows are reported as errors and fail the test.
      });
    }
  }
}
