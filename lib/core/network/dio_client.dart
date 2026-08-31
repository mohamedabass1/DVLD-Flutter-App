import 'package:dio/dio.dart';

import '../../app/env.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/error_interceptor.dart';
import 'interceptors/logging_interceptor.dart';

/// Builds the single shared [Dio] instance used by all feature ApiServices.
class DioClient {
  DioClient._();

  static Dio? _instance;

  static Dio get instance {
    _instance ??= _build();
    return _instance!;
  }

  static Dio _build() {
    final dio = Dio(
      BaseOptions(
        baseUrl: Env.apiBaseUrl,
        connectTimeout: Env.connectTimeout,
        receiveTimeout: Env.receiveTimeout,
        sendTimeout: Env.sendTimeout,
        headers: const {'Accept': 'application/json'},
      ),
    );

    // Order matters: logging first (raw), then auth (currently a no-op —
    // see auth_interceptor.dart), then error parsing last so it sees the
    // final response/error.
    if (Env.enableNetworkLogging) {
      dio.interceptors.add(LoggingInterceptor());
    }
    dio.interceptors.add(AuthInterceptor());
    dio.interceptors.add(ErrorInterceptor());

    return dio;
  }
}
