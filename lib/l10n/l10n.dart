import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Strings for code that runs outside the widget tree (API error mapping,
/// controllers, push notifications). Kept in step with the selected app
/// language by [LocaleController].
abstract final class AppL10n {
  static AppLocalizations current = lookupAppLocalizations(const Locale('ru'));
}
