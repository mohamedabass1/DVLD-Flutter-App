/// A simple, explicit result wrapper returned by every Repository method.
///
/// This avoids throwing exceptions up to the UI/Notifier layer directly and
/// keeps error handling centralized in [core/error/api_error_parser.dart].
sealed class ApiResult<T> {
  const ApiResult();

  /// Convenience helper to map data on success while passing failures through.
  ApiResult<R> map<R>(R Function(T data) transform) {
    final self = this;
    if (self is ApiSuccess<T>) {
      return ApiSuccess<R>(transform(self.data));
    }
    return ApiFailure<R>((self as ApiFailure<T>).message);
  }

  R when<R>({
    required R Function(T data) success,
    required R Function(String message) failure,
  }) {
    final self = this;
    if (self is ApiSuccess<T>) return success(self.data);
    return failure((self as ApiFailure<T>).message);
  }
}

final class ApiSuccess<T> extends ApiResult<T> {
  final T data;
  const ApiSuccess(this.data);
}

final class ApiFailure<T> extends ApiResult<T> {
  final String message;
  const ApiFailure(this.message);
}
