import 'package:dio/dio.dart';

import '../../error/api_error_parser.dart';
import '../../error/app_exception.dart';

/// Converts any [DioException] into a unified [AppException] with a
/// ready-to-display Arabic message, using [ApiErrorParser] (SOP section 0.3).
///
/// Repositories catch [AppException] (via DioException.error) and turn it
/// into an [ApiFailure] — see core/network/api_result.dart.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final message = ApiErrorParser.parse(err);
    final appException = AppException(
      message,
      statusCode: err.response?.statusCode,
    );
    handler.next(
      err.copyWith(error: appException),
    );
  }
}
