
abstract class AppException implements Exception {
  const AppException(
    this.message, {
    this.code,
  });

  final String message;
  final String? code;

  @override
  String toString() {
    return code == null
        ? message
        : '$message (Code: $code)';
  }
}

class NetworkException extends AppException {
  const NetworkException(
    super.message, {
    super.code,
  });
}

class AuthenticationException extends AppException {
  const AuthenticationException(
    super.message, {
    super.code,
  });
}

class AuthorizationException extends AppException {
  const AuthorizationException(
    super.message, {
    super.code,
  });
}

class ServerException extends AppException {
  const ServerException(
    super.message, {
    super.code,
  });
}

class ValidationException extends AppException {
  const ValidationException(
    super.message, {
    super.code,
  });
}

class StorageException extends AppException {
  const StorageException(
    super.message, {
    super.code,
  });
}

class PermissionException extends AppException {
  const PermissionException(
    super.message, {
    super.code,
  });
}

class UnknownException extends AppException {
  const UnknownException(
    super.message, {
    super.code,
  });
}
