import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:dgis_mobile_sdk_map/dgis.dart' as sdk;
import 'app.dart';

final sdk.Context? dgisContext = _initDgis();

sdk.Context? _initDgis() {
  try {
    return sdk.DGis.initialize();
  } catch (_) {
    return null;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ru');
  runApp(const ProviderScope(child: QolqanatApp()));
}