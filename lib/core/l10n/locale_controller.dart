import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/l10n.dart';
import '../storage/preferences.dart';

/// The three launch languages, in the order they are offered to the user.
const appLanguages = [Locale('kk'), Locale('ru'), Locale('en')];

/// Each language's name written in that language, so a person can always
/// find their own language whatever the app is currently showing.
String languageNativeName(Locale locale) => switch (locale.languageCode) {
  'kk' => 'Қазақша',
  'en' => 'English',
  _ => 'Русский',
};

class LocaleController extends StateNotifier<Locale> {
  LocaleController(this._prefs, {Locale? deviceLocale})
    : super(_initial(_prefs, deviceLocale)) {
    _apply(state);
  }

  static const _key = 'app_locale';
  final SharedPreferences _prefs;

  /// True once the person has picked a language themselves.
  bool get hasSavedChoice => _prefs.getString(_key) != null;

  static Locale _initial(SharedPreferences prefs, Locale? deviceLocale) {
    final saved = prefs.getString(_key);
    final supported = appLanguages.map((l) => l.languageCode);
    if (saved != null && supported.contains(saved)) return Locale(saved);
    final device =
        (deviceLocale ?? PlatformDispatcher.instance.locale).languageCode;
    if (supported.contains(device)) return Locale(device);
    return const Locale('ru');
  }

  Future<void> setLocale(Locale locale) async {
    if (!appLanguages.any((l) => l.languageCode == locale.languageCode)) {
      return;
    }
    final next = Locale(locale.languageCode);
    _apply(next);
    state = next;
    await _prefs.setString(_key, next.languageCode);
  }

  static void _apply(Locale locale) {
    AppL10n.current = lookupAppLocalizations(locale);
    Intl.defaultLocale = locale.languageCode;
  }
}

final localeControllerProvider =
    StateNotifierProvider<LocaleController, Locale>(
      (ref) => LocaleController(ref.watch(sharedPreferencesProvider)),
    );
