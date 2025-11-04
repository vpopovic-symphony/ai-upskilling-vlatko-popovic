/// Base error class for application errors
abstract class AppError {
  final String message;
  final String? code;

  const AppError({
    required this.message,
    this.code,
  });

  @override
  String toString() => 'AppError{message: $message, code: $code}';
}

/// Network-related errors
class NetworkError extends AppError {
  const NetworkError({
    required super.message,
    super.code,
  });
}

/// Server-related errors
class ServerError extends AppError {
  final int? statusCode;

  const ServerError({
    required super.message,
    super.code,
    this.statusCode,
  });
}

/// Local storage errors
class StorageError extends AppError {
  const StorageError({
    required super.message,
    super.code,
  });
}

/// Validation errors
class ValidationError extends AppError {
  const ValidationError({
    required super.message,
    super.code,
  });
}

/// Unknown/unexpected errors
class UnknownError extends AppError {
  const UnknownError({
    required super.message,
    super.code,
  });
}
