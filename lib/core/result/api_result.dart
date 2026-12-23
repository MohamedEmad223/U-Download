import 'api_failure.dart';

/// The outcome of a call: a value, or the reason it failed.
sealed class ApiResult<T> {
  const ApiResult();

  const factory ApiResult.success(T data) = ApiSuccess<T>;
  const factory ApiResult.failure(ApiFailure error) = ApiError<T>;

  R when<R>({
    required R Function(T data) success,
    required R Function(ApiFailure error) failure,
  }) {
    return switch (this) {
      ApiSuccess<T>(:final data) => success(data),
      ApiError<T>(:final error) => failure(error),
    };
  }
}

class ApiSuccess<T> extends ApiResult<T> {
  final T data;
  const ApiSuccess(this.data);
}

class ApiError<T> extends ApiResult<T> {
  final ApiFailure error;
  const ApiError(this.error);
}
