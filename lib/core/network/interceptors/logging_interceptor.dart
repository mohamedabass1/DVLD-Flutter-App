import 'dart:developer' as developer;

import 'package:dio/dio.dart';

/// Logs requests/responses/errors to the debug console only.
/// Never enabled in release builds (see Env.enableNetworkLogging).
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    developer.log(
      '--> ${options.method} ${options.uri}\n'
      'headers: ${options.headers}\n'
      'data: ${options.data}',
      name: 'DVLD.HTTP',
    );
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    developer.log(
      '<-- ${response.statusCode} ${response.requestOptions.uri}\n'
      'data: ${response.data}',
      name: 'DVLD.HTTP',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    developer.log(
      '<-- ERROR ${err.response?.statusCode} ${err.requestOptions.uri}\n'
      '${err.message}\n'
      'data: ${err.response?.data}',
      name: 'DVLD.HTTP',
      error: err,
    );
    handler.next(err);
  }
}
