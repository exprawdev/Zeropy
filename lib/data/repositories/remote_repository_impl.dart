
import '../datasources/remote/remote_data_source.dart';

abstract class RemoteRepositoryImpl {
  RemoteRepositoryImpl(this.remoteDataSource);

  final RemoteDataSource remoteDataSource;

  Future<Map<String, dynamic>> getData(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    return remoteDataSource.get(
      path,
      queryParameters: queryParameters,
    );
  }

  Future<Map<String, dynamic>> postData(
    String path, {
    Map<String, dynamic>? data,
  }) {
    return remoteDataSource.post(
      path,
      data: data,
    );
  }

  Future<Map<String, dynamic>> putData(
    String path, {
    Map<String, dynamic>? data,
  }) {
    return remoteDataSource.put(
      path,
      data: data,
    );
  }

  Future<Map<String, dynamic>> deleteData(
    String path, {
    Map<String, dynamic>? data,
  }) {
    return remoteDataSource.delete(
      path,
      data: data,
    );
  }
}
