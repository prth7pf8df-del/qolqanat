import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qolqanat/core/theme/app_theme.dart';
import 'package:qolqanat/ds/marketplace.dart';
import 'package:qolqanat/features/auth/data/auth_models.dart';
import 'package:qolqanat/l10n/app_localizations.dart';

void main() {
  // Real font metrics: the default test font draws every glyph as a square
  // and makes text far wider than on a phone.
  setUpAll(() async {
    final font = FontLoader('Onest')
      ..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Onest-Variable.ttf').readAsBytesSync())));
    await font.load();
  });
  for (final count in [0, 128]) {
    for (final loc in ['ru', 'kk', 'en']) {
      testWidgets('procard 360dp x1.3 $loc reviews=$count', (t) async {
        t.view.physicalSize = const Size(720, 1520);
        t.view.devicePixelRatio = 2;
        final p = ProviderProfile.fromJson({
          'id': 1, 'display_name': 'Бауыржан Жумабеков', 'rating_avg': '4.8', 'reviews_count': count, 'experience_years': 12,
          'services': [{'id': 1, 'service': 1, 'service_name': 'Покраска', 'category_name': 'Ремонт', 'price': '7000', 'pricing_type': 'fixed', 'is_active': true}],
        });
        await t.pumpWidget(MediaQuery(
          data: const MediaQueryData(size: Size(360, 760), textScaler: TextScaler.linear(1.3)),
          child: MaterialApp(
            theme: AppTheme.light,
            locale: Locale(loc),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
            builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: const TextScaler.linear(1.3)), child: child!),
            home: Scaffold(body: ListView(padding: const EdgeInsets.all(20), children: [ProCard(provider: p, onTap: () {})])),
          ),
        ));
        await t.pump();
        expect(t.takeException(), isNull);
      });
    }
  }
}
