import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/dio_client.dart';
import '../models/login_response_dto.dart';

/// Handles login + local session persistence.
///
/// Per SOP section 0.2: DVLD.API has no token-based auth today. "Login" here
/// means: call POST /api/Users/login, and if successful + isActive, persist
/// the LoginResponseDto locally via flutter_secure_storage as the app's
/// session. No Authorization header is ever sent (see AuthInterceptor).
class AuthRepository {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  static const _sessionKey = 'dvld_session_user';

  AuthRepository({Dio? dio, FlutterSecureStorage? storage})
      : _dio = dio ?? DioClient.instance,
        _storage = storage ?? const FlutterSecureStorage();

  Future<ApiResult<LoginResponseDto>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/api/Users/login',
        data: {'username': username, 'password': password},
      );
      final dto = LoginResponseDto.fromJson(response.data as Map<String, dynamic>);

      if (!dto.isActive) {
        return const ApiFailure('الحساب غير مفعل. الرجاء التواصل مع الإدارة.');
      }

      await _storage.write(key: _sessionKey, value: jsonEncode(dto.toJson()));
      return ApiSuccess(dto);
    } on DioException catch (e) {
      final message = e.error is AppException ? (e.error as AppException).message : 'فشل تسجيل الدخول';
      return ApiFailure(message);
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع أثناء تسجيل الدخول');
    }
  }

  /// Restores a previously saved local session, if any.
  Future<LoginResponseDto?> restoreSession() async {
    final raw = await _storage.read(key: _sessionKey);
    if (raw == null) return null;
    try {
      return LoginResponseDto.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: _sessionKey);
  }
}
