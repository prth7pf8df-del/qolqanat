import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/preferences.dart';

/// Whether the first-launch language and city step has been completed.
class OnboardingController extends StateNotifier<bool> {
  OnboardingController(this._prefs) : super(_prefs.getBool(_key) ?? false);

  static const _key = 'onboarding_done';
  final SharedPreferences _prefs;

  Future<void> complete() async {
    await _prefs.setBool(_key, true);
    state = true;
  }
}

final onboardingControllerProvider =
    StateNotifierProvider<OnboardingController, bool>(
      (ref) => OnboardingController(ref.watch(sharedPreferencesProvider)),
    );
