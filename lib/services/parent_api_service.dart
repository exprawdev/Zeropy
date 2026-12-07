
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../app/app_config.dart';

class ParentApiService {
  ParentApiService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.apiBaseUrl,
                connectTimeout: Duration(
                  seconds: AppConfig.connectionTimeoutSeconds,
                ),
                receiveTimeout: Duration(
                  seconds: AppConfig.receiveTimeoutSeconds,
                ),
                headers: {
                  'Accept': 'application/json',
                  'Content-Type': 'application/json',
                },
              ),
            );

  final Dio _dio;

  Future<Map<String, dynamic>> syncParent() async {
    final data = await _postAuthenticated('/api/parent/sync');

    final parent = data['parent'];

    if (parent is! Map) {
      throw StateError('Invalid parent response from server.');
    }

    return Map<String, dynamic>.from(parent);
  }

  Future<String> getPairingCode() async {
    final data = await _postAuthenticated(
      '/api/parent/pairing-code',
    );

    return _extractPairingCode(data);
  }

  Future<String> resetPairingCode() async {
    final data = await _postAuthenticated(
      '/api/parent/pairing-code/reset',
    );

    return _extractPairingCode(data);
  }

  Future<Map<String, dynamic>> _postAuthenticated(
    String endpoint,
  ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('No authenticated Firebase user.');
    }

    final idToken = await user.getIdToken(true);

    if (idToken == null || idToken.isEmpty) {
      throw StateError('Unable to obtain Firebase ID token.');
    }

    final response = await _dio.post(
      endpoint,
      options: Options(
        headers: {
          'Authorization': 'Bearer $idToken',
        },
      ),
    );

    final responseData = response.data;

    if (responseData is! Map) {
      throw StateError('Invalid server response.');
    }

    final data = Map<String, dynamic>.from(responseData);

    if (data['success'] != true) {
      throw StateError(
        data['message']?.toString() ??
            'Server request failed.',
      );
    }

    return data;
  }

  String _extractPairingCode(Map<String, dynamic> data) {
    final code = data['pairing_code'];

    if (code is! String ||
        !RegExp(r'^\d{6}$').hasMatch(code)) {
      throw StateError('Invalid pairing code received.');
    }

    return code;
  }
}
