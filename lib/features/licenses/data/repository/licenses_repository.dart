import 'package:dio/dio.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/dio_client.dart';
import '../models/license_dto.dart';

/// Wraps all /api/Licenses endpoints (SOP section 0.8).
class LicensesRepository {
  final Dio _dio;
  LicensesRepository({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<ApiResult<List<LicenseDto>>> getAll() => _getList('/api/Licenses');
  Future<ApiResult<List<LicenseDto>>> getActive() => _getList('/api/Licenses/active');
  Future<ApiResult<List<LicenseDto>>> getInactive() => _getList('/api/Licenses/inactive');
  Future<ApiResult<List<LicenseDto>>> getByDriver(int driverId) => _getList('/api/Licenses/driver/$driverId');
  Future<ApiResult<List<LicenseDto>>> getByPerson(int personId) => _getList('/api/Licenses/person/$personId');

  Future<ApiResult<List<LicenseDto>>> _getList(String path) async {
    try {
      final response = await _dio.get(path);
      final list = (response.data as List).map((e) => LicenseDto.fromJson(e as Map<String, dynamic>)).toList();
      return ApiSuccess(list);
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<LicenseDto>> getById(int id) async {
    try {
      final response = await _dio.get('/api/Licenses/$id');
      return ApiSuccess(LicenseDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<LicenseDto>> getByLicenseNo(String licenseNo) async {
    try {
      final response = await _dio.get('/api/Licenses/license-no/$licenseNo');
      return ApiSuccess(LicenseDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<LicenseDto>> issue({required int applicationId, required int createdByUserId}) async {
    try {
      final response = await _dio.post('/api/Licenses/issue', data: {
        'applicationID': applicationId,
        'createdByUserID': createdByUserId,
      });
      return ApiSuccess(LicenseDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<void>> deactivate(int id) async {
    try {
      await _dio.put('/api/Licenses/$id/deactivate');
      return const ApiSuccess(null);
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  String _msg(DioException e) => e.error is AppException ? (e.error as AppException).message : 'فشل الاتصال بالخادم';
}
