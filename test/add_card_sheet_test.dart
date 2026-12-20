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
import 'package:qolqanat/features/payments/presentation/cards_screen.dart';
import 'package:qolqanat/l10n/app_localizations.dart';

void main() {
  setUpAll(() async {
    final font = FontLoader('Onest')
      ..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Onest-Variable.ttf').readAsBytesSync())));
    await font.load();
  });
  for (final loc in ['ru', 'kk', 'en']) {
    testWidgets('add card sheet: bank list and number fit 360dp x1.3 ($loc)', (t) async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      t.view.physicalSize = const Size(720, 1520);
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await t.pumpWidget(ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: Locale(loc),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
          builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: const TextScaler.linear(1.3)), child: child!),
          home: Consumer(builder: (context, ref, _) => Scaffold(
            body: Center(child: TextButton(onPressed: () => showAddCardSheet(context, ref), child: const Text('open'))),
          )),
        ),
      ));
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      expect(find.text('Kaspi Bank'), findsOneWidget);
      expect(find.byType(TextFormField), findsOneWidget); // number only, no expiry or CVV

      // Saving without a bank and with a typo in the number shows both errors
      // and sends nothing.
      await t.enterText(find.byType(TextFormField), '4242424242424241');
      final save = find.byType(FilledButton);
      await t.ensureVisible(save);
      await t.tap(save);
      await t.pump();
      final l10n = await AppLocalizations.delegate.load(Locale(loc));
      expect(find.text(l10n.chooseBankError), findsOneWidget);
      expect(find.text(l10n.cardNumberInvalid), findsOneWidget);
      expect(find.text('4242 4242 4242 4241'), findsOneWidget);
    });
  }
}
