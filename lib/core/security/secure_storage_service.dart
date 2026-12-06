
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/storage_constants.dart';
import '../errors/app_exceptions.dart';

class SecureStorageService {
  SecureStorageService({
    FlutterSecureStorage? storage,
  }) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<void> saveAccessToken(String token) async {
    await _write(StorageConstants.accessToken, token);
  }

  Future<String?> getAccessToken() async {
    return _read(StorageConstants.accessToken);
  }

  Future<void> saveRefreshToken(String token) async {
    await _write(StorageConstants.refreshToken, token);
  }

  Future<String?> getRefreshToken() async {
    return _read(StorageConstants.refreshToken);
  }

  Future<void> saveFirebaseUid(String uid) async {
    await _write(StorageConstants.firebaseUid, uid);
  }

  Future<String?> getFirebaseUid() async {
    return _read(StorageConstants.firebaseUid);
  }

  Future<void> saveDeviceSessionId(String sessionId) async {
    await _write(StorageConstants.deviceSessionId, sessionId);
  }

  Future<String?> getDeviceSessionId() async {
    return _read(StorageConstants.deviceSessionId);
  }

  Future<void> deleteAccessToken() async {
    await _delete(StorageConstants.accessToken);
  }

  Future<void> deleteRefreshToken() async {
    await _delete(StorageConstants.refreshToken);
  }

  Future<void> clearSession() async {
    try {
      await _storage.deleteAll();
    } catch (error) {
      throw StorageException(
        'Failed to clear secure session data.',
        code: error.runtimeType.toString(),
      );
    }
  }

  Future<void> _write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (error) {
      throw StorageException(
        'Failed to save secure data.',
        code: error.runtimeType.toString(),
      );
    }
  }

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (error) {
      throw StorageException(
        'Failed to read secure data.',
        code: error.runtimeType.toString(),
      );
    }
  }

  Future<void> _delete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (error) {
      throw StorageException(
        'Failed to delete secure data.',
        code: error.runtimeType.toString(),
      );
    }
  }
}
