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
import 'package:qolqanat/features/auth/presentation/login_screen.dart';
import 'package:qolqanat/features/auth/presentation/register_screen.dart';
import 'package:qolqanat/l10n/app_localizations.dart';

void main() {
  // Real font metrics: the default test font draws every glyph as a square
  // and makes text far wider than on a phone.
  setUpAll(() async {
    final font = FontLoader('Onest')
      ..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Onest-Variable.ttf').readAsBytesSync())));
    await font.load();
  });
  // A 360dp phone with 130% text, like the Galaxy A10 this was reported on.
  for (final loc in ['ru', 'kk', 'en']) {
    for (final entry in {'login': const LoginScreen(), 'register': const RegisterScreen()}.entries) {
      testWidgets('${entry.key} fits 360dp x1.3 ($loc)', (t) async {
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
            home: entry.value,
          ),
        ));
        await t.pump(const Duration(milliseconds: 500));
        // Layout overflows are reported as errors and fail the test.
      });
    }
  }
}
