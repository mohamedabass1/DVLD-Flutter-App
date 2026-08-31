import 'package:dio/dio.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/dio_client.dart';
import '../../../licenses/data/models/license_dto.dart';
import '../models/driver_dto.dart';

/// Wraps all /api/Drivers endpoints (SOP section 0.8).
class DriversRepository {
  final Dio _dio;
  DriversRepository({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<ApiResult<List<DriverDto>>> getAll() async {
    try {
      final response = await _dio.get('/api/Drivers');
      final list = (response.data as List).map((e) => DriverDto.fromJson(e as Map<String, dynamic>)).toList();
      return ApiSuccess(list);
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<DriverDto>> getById(int id) async {
    try {
      final response = await _dio.get('/api/Drivers/$id');
      return ApiSuccess(DriverDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<DriverDto>> getByPerson(int personId) async {
    try {
      final response = await _dio.get('/api/Drivers/person/$personId');
      return ApiSuccess(DriverDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<List<LicenseDto>>> getLicenses(int driverId) async {
    try {
      final response = await _dio.get('/api/Drivers/$driverId/licenses');
      final list = (response.data as List).map((e) => LicenseDto.fromJson(e as Map<String, dynamic>)).toList();
      return ApiSuccess(list);
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  String _msg(DioException e) => e.error is AppException ? (e.error as AppException).message : 'فشل الاتصال بالخادم';
}
