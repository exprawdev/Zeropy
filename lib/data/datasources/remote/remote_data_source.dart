
abstract interface class RemoteDataSource {
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  });

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? data,
  });

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? data,
  });

  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, dynamic>? data,
  });
}
