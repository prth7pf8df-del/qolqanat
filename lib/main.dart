import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dgis_mobile_sdk_map/dgis.dart' as sdk;
import 'app.dart';
import 'core/storage/preferences.dart';

final sdk.Context? dgisContext = _initDgis();

sdk.Context? _initDgis() {
  try {
    return sdk.DGis.initialize();
  } catch (_) {
    return null;
  }
}

void main() async {
  LucideIcons.forceCompileTimeTreeShaking();
  WidgetsFlutterBinding.ensureInitialized();
  final results = await Future.wait([
    SharedPreferences.getInstance(),
    initializeDateFormatting(),
  ]);
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(
          results.first as SharedPreferences,
        ),
      ],
      child: const QolqanatApp(),
    ),
  );
}