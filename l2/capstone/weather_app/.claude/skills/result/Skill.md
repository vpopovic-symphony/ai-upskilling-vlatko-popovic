---
name: Result Pattern
description: Type-safe error handling with Result<A, B>, fold(), map(), flatMap()
version: 1.1.0
---

# Result<A, B> Pattern

Type-safe way to represent success/failure without exceptions.

## Implementation

```dart
abstract sealed class Result<A, B> {
  const Result();

  /// Handle both success and failure cases
  R fold<R>(
    R Function(A success) onSuccess,
    R Function(B failure) onFailure,
  ) {
    return switch (this) {
      _Success(:final data) => onSuccess(data),
      _Failure(:final error) => onFailure(error),
    };
  }

  /// Transform success value
  Result<C, B> map<C>(C Function(A data) fn) {
    return fold(
      onSuccess: (data) => Result.success(fn(data)),
      onFailure: (error) => Result.failure(error),
    );
  }

  /// Chain Result operations
  Result<C, B> flatMap<C>(Result<C, B> Function(A data) fn) {
    return fold(
      onSuccess: fn,
      onFailure: (error) => Result.failure(error),
    );
  }

  /// Constructors
  factory Result.success(A data) = _Success;
  factory Result.failure(B error) = _Failure;
}

final class _Success<A, B> extends Result<A, B> {
  final A data;
  const _Success(this.data);
}

final class _Failure<A, B> extends Result<A, B> {
  final B error;
  const _Failure(this.error);
}
```

## Usage

```dart
// In Repository - catch exceptions, return Result
Future<Result<List<Todo>, AppError>> getTodos() async {
  try {
    final todos = await _datasource.fetchTodos();
    return Result.success(todos);
  } catch (e) {
    return Result.failure(AppError.database('$e'));
  }
}

// In UseCase - return Result directly
Future<Result<List<Todo>, AppError>> call() async {
  return _repository.getTodos();
}

// In BLoC - handle with fold()
result.fold(
  onSuccess: (todos) => emit(TodoLoaded(todos)),
  onFailure: (error) => emit(TodoError(error.message)),
);
```

## AppError Types

```dart
sealed class AppError {
  final String message;
  const AppError(this.message);

  factory AppError.network(String msg) = NetworkError;
  factory AppError.server(String msg) = ServerError;
  factory AppError.database(String msg) = DatabaseError;
  factory AppError.unknown(String msg) = UnknownError;
}

class NetworkError extends AppError {
  const NetworkError(super.message);
}

class ServerError extends AppError {
  const ServerError(super.message);
}

class DatabaseError extends AppError {
  const DatabaseError(super.message);
}

class UnknownError extends AppError {
  const UnknownError(super.message);
}
```

## Checklist

- ✅ Use sealed class for Result
- ✅ Generic types: `A` (success), `B` (error)
- ✅ Implement fold(), map(), flatMap()
- ✅ Repository catches exceptions → returns Result.failure()
- ✅ UseCase returns Result directly
- ✅ BLoC uses result.fold() for handling
- ✅ Always use AppError for failure type
