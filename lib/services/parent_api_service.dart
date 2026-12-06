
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
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('No authenticated Firebase user.');
    }

    final idToken = await user.getIdToken(true);

    if (idToken == null || idToken.isEmpty) {
      throw StateError('Unable to obtain Firebase ID token.');
    }

    final response = await _dio.post(
      '/api/parent/sync',
      options: Options(
        headers: {
          'Authorization': 'Bearer $idToken',
        },
      ),
    );

    final data = response.data;

    if (data is! Map<String, dynamic> ||
        data['success'] != true) {
      throw StateError('Parent account synchronization failed.');
    }

    final parent = data['parent'];

    if (parent is! Map<String, dynamic>) {
      throw StateError('Invalid parent response from server.');
    }

    return parent;
  }
}
