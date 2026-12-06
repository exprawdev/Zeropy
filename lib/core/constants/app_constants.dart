
class AppConstants {
  AppConstants._();

  static const String appName = 'Zeropy';
  static const String appDescription = 'Zeropy Parent Application';

  static const int maxConnectedDevices = 4;

  static const int pairingCodeLength = 6;
  static const int pairingCodeExpiryMinutes = 15;

  static const int defaultRequestTimeoutSeconds = 30;

  static const String mapTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  static const String mapUserAgent = 'com.exprawdev.zeropy';

  static const String supportEmail = '';
}
