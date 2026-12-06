
import 'package:dio/dio.dart';

import '../../../../core/network/api_client.dart';
import 'remote_data_source.dart';

class ApiRemoteDataSource implements RemoteDataSource {
  ApiRemoteDataSource(this.apiClient);

  final ApiClient apiClient;

  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await apiClient.get<dynamic>(
      path,
      queryParameters: queryParameters,
    );

    return _parseResponse(response.data);
  }

  @override
  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? data,
  }) async {
    final response = await apiClient.post<dynamic>(
      path,
      data: data,
    );

    return _parseResponse(response.data);
  }

  @override
  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? data,
  }) async {
    final response = await apiClient.put<dynamic>(
      path,
      data: data,
    );

    return _parseResponse(response.data);
  }

  @override
  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, dynamic>? data,
  }) async {
    final response = await apiClient.dio.delete<dynamic>(
      path,
      data: data,
    );

    return _parseResponse(response.data);
  }

  Map<String, dynamic> _parseResponse(dynamic responseData) {
    if (responseData == null) {
      return <String, dynamic>{};
    }

    if (responseData is Map<String, dynamic>) {
      return responseData;
    }

    if (responseData is Map) {
      return Map<String, dynamic>.from(responseData);
    }

    throw const FormatException(
      'Invalid API response format. Expected JSON object.',
    );
  }
}
