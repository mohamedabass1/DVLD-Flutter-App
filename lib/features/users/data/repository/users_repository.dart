import 'package:dio/dio.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/dio_client.dart';
import '../models/user_dto.dart';

/// Wraps all /api/Users endpoints EXCEPT /login (that's in AuthRepository).
/// See SOP section 0.8/0.9.
class UsersRepository {
  final Dio _dio;
  UsersRepository({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<ApiResult<List<UserDto>>> getAll() async {
    try {
      final response = await _dio.get('/api/Users');
      final list = (response.data as List).map((e) => UserDto.fromJson(e as Map<String, dynamic>)).toList();
      return ApiSuccess(list);
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<UserDto>> getById(int id) async {
    try {
      final response = await _dio.get('/api/Users/$id');
      return ApiSuccess(UserDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<UserDto>> getByUsername(String username) async {
    try {
      final response = await _dio.get('/api/Users/username/$username');
      return ApiSuccess(UserDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<UserDto>> create({
    required int personId,
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post('/api/Users', data: {
        'personID': personId,
        'username': username,
        'password': password,
      });
      return ApiSuccess(UserDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<UserDto>> update(int id, {required String username}) async {
    try {
      final response = await _dio.put('/api/Users/$id', data: {'username': username});
      return ApiSuccess(UserDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<void>> delete(int id) async {
    try {
      await _dio.delete('/api/Users/$id');
      return const ApiSuccess(null);
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<void>> activate(int id) async {
    try {
      await _dio.put('/api/Users/$id/activate');
      return const ApiSuccess(null);
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<void>> deactivate(int id) async {
    try {
      await _dio.put('/api/Users/$id/deactivate');
      return const ApiSuccess(null);
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }
  Future<ApiResult<void>> changePassword(
    int id, {
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _dio.put('/api/Users/$id/change-password', data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });
      return const ApiSuccess(null);
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  String _msg(DioException e) => e.error is AppException ? (e.error as AppException).message : 'فشل الاتصال بالخادم';
}
