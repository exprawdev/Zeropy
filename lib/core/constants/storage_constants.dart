
class StorageConstants {
  StorageConstants._();

  // Shared Preferences
  static const String themeMode = 'theme_mode';
  static const String onboardingCompleted = 'onboarding_completed';
  static const String selectedLanguage = 'selected_language';
  static const String mapLastLatitude = 'map_last_latitude';
  static const String mapLastLongitude = 'map_last_longitude';

  // Secure Storage
  static const String accessToken = 'zeropy_access_token';
  static const String refreshToken = 'zeropy_refresh_token';
  static const String firebaseUid = 'zeropy_firebase_uid';
  static const String deviceSessionId = 'zeropy_device_session_id';

  // Local Cache
  static const String cachedParentProfile = 'cached_parent_profile';
  static const String cachedDevices = 'cached_devices';
  static const String cachedNotifications = 'cached_notifications';
}
