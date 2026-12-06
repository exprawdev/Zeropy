
import '../../app/app_config.dart';

class ApiConstants {
  ApiConstants._();

  static String get baseUrl => AppConfig.apiBaseUrl;

  // Health
  static const String health = '/health';

  // Authentication
  static const String authVerify = '/auth/verify';

  // Parent account
  static const String parentProfile = '/parent/profile';

  // Devices
  static const String devices = '/devices';
  static String deviceDetails(String deviceId) =>
      '/devices/$deviceId';
  static String revokeDevice(String deviceId) =>
      '/devices/$deviceId/revoke';

  // Pairing
  static const String pairingCode = '/pairing/code';
  static const String pairingRequests = '/pairing/requests';
  static String approvePairing(String requestId) =>
      '/pairing/requests/$requestId/approve';
  static String rejectPairing(String requestId) =>
      '/pairing/requests/$requestId/reject';

  // Live location
  static const String liveLocation = '/location';

  // Notifications
  static const String notifications = '/notifications';

  // Streaming
  static const String streamingSessions = '/streaming/sessions';
  static const String webrtcSession = '/streaming/webrtc';
  static const String hlsSession = '/streaming/hls';
}
