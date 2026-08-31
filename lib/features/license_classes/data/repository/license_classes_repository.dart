import 'package:dio/dio.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/dio_client.dart';
import '../models/license_class_dto.dart';

/// Wraps GET /api/LicenseClasses, /{id}, /by-name/{name}.
class LicenseClassesRepository {
  final Dio _dio;
  LicenseClassesRepository({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<ApiResult<List<LicenseClassDto>>> getAll() async {
    try {
      final response = await _dio.get('/api/LicenseClasses');
      final list = (response.data as List).map((e) => LicenseClassDto.fromJson(e as Map<String, dynamic>)).toList();
      return ApiSuccess(list);
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<LicenseClassDto>> getById(int id) async {
    try {
      final response = await _dio.get('/api/LicenseClasses/$id');
      return ApiSuccess(LicenseClassDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<LicenseClassDto>> getByName(String name) async {
    try {
      final response = await _dio.get('/api/LicenseClasses/by-name/$name');
      return ApiSuccess(LicenseClassDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  String _msg(DioException e) => e.error is AppException ? (e.error as AppException).message : 'فشل الاتصال بالخادم';
}
