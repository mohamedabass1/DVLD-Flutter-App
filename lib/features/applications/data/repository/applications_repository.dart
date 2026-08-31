import 'package:dio/dio.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/dio_client.dart';
import '../models/application_dto.dart';

/// Wraps all /api/Applications endpoints (SOP section 0.8).
class ApplicationsRepository {
  final Dio _dio;
  ApplicationsRepository({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<ApiResult<List<ApplicationDto>>> getAll() => _getList('/api/Applications');
  Future<ApiResult<List<ApplicationDto>>> getPending() => _getList('/api/Applications/pending');
  Future<ApiResult<List<ApplicationDto>>> getApproved() => _getList('/api/Applications/approved');
  Future<ApiResult<List<ApplicationDto>>> getRejected() => _getList('/api/Applications/rejected');
  Future<ApiResult<List<ApplicationDto>>> getByPerson(int personId) =>
      _getList('/api/Applications/person/$personId');

  Future<ApiResult<List<ApplicationDto>>> _getList(String path) async {
    try {
      final response = await _dio.get(path);
      final list = (response.data as List).map((e) => ApplicationDto.fromJson(e as Map<String, dynamic>)).toList();
      return ApiSuccess(list);
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<ApplicationDto>> getById(int id) async {
    try {
      final response = await _dio.get('/api/Applications/$id');
      return ApiSuccess(ApplicationDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<int>> getStatus(int id) async {
    try {
      final response = await _dio.get('/api/Applications/$id/status');
      // Response shape isn't formally documented beyond "status" — handle
      // both a raw int and a wrapped object defensively.
      final data = response.data;
      if (data is int) return ApiSuccess(data);
      if (data is Map<String, dynamic> && data['status'] != null) {
        return ApiSuccess(data['status'] is int ? data['status'] as int : int.parse(data['status'].toString()));
      }
      return const ApiFailure('تعذر قراءة حالة الطلب');
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<ApplicationDto>> create({
    required int personId,
    required int licenseClassId,
    required int createdByUserId,
  }) async {
    try {
      final response = await _dio.post('/api/Applications', data: {
        'personID': personId,
        'licenseClassID': licenseClassId,
        'createdByUserID': createdByUserId,
      });
      return ApiSuccess(ApplicationDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<void>> approve(int id) async {
    try {
      await _dio.put('/api/Applications/$id/approve');
      return const ApiSuccess(null);
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<void>> reject(int id) async {
    try {
      await _dio.put('/api/Applications/$id/reject');
      return const ApiSuccess(null);
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  String _msg(DioException e) => e.error is AppException ? (e.error as AppException).message : 'فشل الاتصال بالخادم';
}
