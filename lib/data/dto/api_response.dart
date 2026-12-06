
class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    this.message,
    this.data,
    this.error,
  });

  final bool success;
  final String? message;
  final T? data;
  final String? error;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json, {
    T Function(dynamic value)? fromJsonT,
  }) {
    final rawData = json['data'];

    return ApiResponse<T>(
      success: json['success'] == true,
      message: json['message'] as String?,
      data: rawData == null
          ? null
          : fromJsonT != null
              ? fromJsonT(rawData)
              : rawData as T?,
      error: json['error'] as String?,
    );
  }

  Map<String, dynamic> toJson({
    dynamic Function(T value)? toJsonT,
  }) {
    return {
      'success': success,
      'message': message,
      'data': data == null
          ? null
          : toJsonT != null
              ? toJsonT(data as T)
              : data,
      'error': error,
    };
  }
}
