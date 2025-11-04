/// Type-safe way to represent success/failure without exceptions.
sealed class Result<A, B> {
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
      (data) => Result.success(fn(data)),
      (error) => Result.failure(error),
    );
  }

  /// Chain Result operations
  Result<C, B> flatMap<C>(Result<C, B> Function(A data) fn) {
    return fold(
      fn,
      (error) => Result.failure(error),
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
