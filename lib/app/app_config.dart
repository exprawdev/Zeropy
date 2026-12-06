
class AppConfig {
  AppConfig._();

  static const String appName = 'Zeropy';
  static const String appVersion = '1.0.0';

  static const String apiBaseUrl = String.fromEnvironment(
    'ZEROPY_API_URL',
    defaultValue: 'https://zeropy-api.exprawdev.workers.dev',
  );

  static const int connectionTimeoutSeconds = 30;
  static const int receiveTimeoutSeconds = 30;

  static const int maxConnectedDevices = 4;

  static const String firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'zeropy-dev',
  );

  static const bool enableDebugLogs = bool.fromEnvironment(
    'ZEROPY_DEBUG',
    defaultValue: false,
  );
}
