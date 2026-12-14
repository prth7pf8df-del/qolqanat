class AppConfig {
  // Change this to your Railway/public backend URL for production.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );

  static const String wsBaseUrl = String.fromEnvironment(
    'WS_BASE_URL',
    defaultValue: 'ws://10.0.2.2:8000/ws',
  );

  // 2GIS key is loaded from asset (dgissdk.key) when available.
  static const String dgisKeyAsset = 'assets/dgissdk.key';
}
