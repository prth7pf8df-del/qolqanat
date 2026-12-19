import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qolqanat/core/l10n/locale_controller.dart';
import 'package:qolqanat/core/location/cities.dart';
import 'package:qolqanat/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _arb(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _placeholders(String value) =>
    RegExp(r'\{(\w+)[,}]').allMatches(value).map((m) => m.group(1)!).toSet();

void main() {
  test('Kazakh and English cover every Russian string', () {
    final ru = _arb('ru');
    final keys = ru.keys.where((k) => !k.startsWith('@')).toSet();
    for (final lang in ['kk', 'en']) {
      final other = _arb(lang);
      final otherKeys = other.keys.where((k) => !k.startsWith('@')).toSet();
      expect(otherKeys, keys, reason: 'app_$lang.arb keys');
      for (final key in keys.where((k) => k != '@@locale')) {
        final value = other[key] as String;
        expect(value.trim(), isNotEmpty, reason: '$lang:$key is empty');
        expect(
          _placeholders(value),
          _placeholders(ru[key] as String),
          reason: '$lang:$key placeholders',
        );
      }
    }
  });

  test('plurals read naturally', () {
    final ru = lookupAppLocalizations(const Locale('ru'));
    expect(ru.reviewsCount(1), '1 отзыв');
    expect(ru.reviewsCount(3), '3 отзыва');
    expect(ru.reviewsCount(5), '5 отзывов');
    expect(ru.yearsExperience(21), '21 год опыта');
    final en = lookupAppLocalizations(const Locale('en'));
    expect(en.reviewsCount(1), '1 review');
    expect(en.reviewsCount(0), 'no reviews');
    final kk = lookupAppLocalizations(const Locale('kk'));
    expect(kk.reviewsCount(4), '4 пікір');
  });

  test('city names follow the app language', () {
    final city = cityById('kyzylorda');
    expect(
      city.localizedName(lookupAppLocalizations(const Locale('kk'))),
      'Қызылорда',
    );
    expect(
      city.localizedName(lookupAppLocalizations(const Locale('en'))),
      'Kyzylorda',
    );
    expect(city.apiName, 'Кызылорда');
    expect(cityFromApiName('Қызылорда'), city);
    expect(cityFromApiName('Shymkent'), isNull);
  });

  group('LocaleController', () {
    test('uses the device language when it is supported', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final c = LocaleController(prefs, deviceLocale: const Locale('kk', 'KZ'));
      expect(c.state, const Locale('kk'));
      expect(AppL10n.current.localeName, 'kk');
    });

    test('falls back to Russian for other device languages', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final c = LocaleController(prefs, deviceLocale: const Locale('de'));
      expect(c.state, const Locale('ru'));
    });

    test('remembers the chosen language', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await LocaleController(
        prefs,
        deviceLocale: const Locale('ru'),
      ).setLocale(const Locale('en'));
      final again = LocaleController(prefs, deviceLocale: const Locale('ru'));
      expect(again.state, const Locale('en'));
      expect(AppL10n.current.signIn, 'Sign in');
    });
  });
}
