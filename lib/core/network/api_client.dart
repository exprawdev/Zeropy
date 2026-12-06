
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../app/app_config.dart';
import 'auth_interceptor.dart';
import '../errors/app_exceptions.dart';

class ApiClient {
  ApiClient({FirebaseAuth? firebaseAuth}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: Duration(
          seconds: AppConfig.connectionTimeoutSeconds,
        ),
        receiveTimeout: Duration(
          seconds: AppConfig.receiveTimeoutSeconds,
        ),
        sendTimeout: Duration(
          seconds: AppConfig.connectionTimeoutSeconds,
        ),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      AuthInterceptor(
        firebaseAuth ?? FirebaseAuth.instance,
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) {
          handler.next(error);
        },
      ),
    );
  }

  late final Dio _dio;

  Dio get dio => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        options: options,
      );
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        options: options,
      );
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<Response<T>> delete<T>(
    String path, {
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        options: options,
      );
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  AppException _mapError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkException(
          'Unable to connect to the Zeropy server.',
        );

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;

        if (statusCode == 401) {
          return const AuthenticationException(
            'Authentication is required.',
          );
        }

        if (statusCode == 403) {
          return const AuthorizationException(
            'Access is not permitted.',
          );
        }

        if (statusCode != null && statusCode >= 500) {
          return ServerException(
            'The server returned an error.',
            code: statusCode.toString(),
          );
        }

        return ServerException(
          'The request could not be completed.',
          code: statusCode?.toString(),
        );

      default:
        return UnknownException(
          error.message ?? 'An unexpected network error occurred.',
        );
    }
  }
}
