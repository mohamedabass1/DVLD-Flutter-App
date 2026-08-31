import 'package:dio/dio.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/dio_client.dart';
import '../../../applications/data/models/application_dto.dart';
import '../../../licenses/data/models/license_dto.dart';
import '../models/dashboard_dto.dart';

/// Wraps all /api/Dashboard endpoints (SOP section 0.8).
class DashboardRepository {
  final Dio _dio;
  DashboardRepository({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<ApiResult<DashboardDto>> getStatistics() async {
    try {
      final response = await _dio.get('/api/Dashboard/statistics');
      return ApiSuccess(DashboardDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<List<ApplicationDto>>> getRecentApplications() async {
    try {
      final response = await _dio.get('/api/Dashboard/recent-applications');
      final list = (response.data as List).map((e) => ApplicationDto.fromJson(e as Map<String, dynamic>)).toList();
      return ApiSuccess(list);
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<List<LicenseDto>>> getRecentLicenses() async {
    try {
      final response = await _dio.get('/api/Dashboard/recent-licenses');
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
