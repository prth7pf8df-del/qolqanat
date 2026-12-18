
class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://qolqanat-production.up.railway.app/api',
  );

  static const String wsBaseUrl = String.fromEnvironment(
    'WS_BASE_URL',
    defaultValue: 'wss://qolqanat-production.up.railway.app/ws',
  );

  static const String googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '13435044927-pb3jdrhn4rotd3klo09iogcau336cngh.apps.googleusercontent.com',
  );

  static const String dgisKeyAsset = 'assets/dgissdk.key';
}
