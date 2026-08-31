import 'package:dio/dio.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/dio_client.dart';
import '../models/country_dto.dart';

/// Wraps GET /api/Countries, GET /api/Countries/{id}, GET /api/Countries/by-name/{name}.
class CountriesRepository {
  final Dio _dio;
  CountriesRepository({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<ApiResult<List<CountryDto>>> getAll() async {
    try {
      final response = await _dio.get('/api/Countries');
      final list = (response.data as List).map((e) => CountryDto.fromJson(e as Map<String, dynamic>)).toList();
      return ApiSuccess(list);
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<CountryDto>> getById(int id) async {
    try {
      final response = await _dio.get('/api/Countries/$id');
      return ApiSuccess(CountryDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<CountryDto>> getByName(String name) async {
    try {
      final response = await _dio.get('/api/Countries/by-name/$name');
      return ApiSuccess(CountryDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  String _msg(DioException e) => e.error is AppException ? (e.error as AppException).message : 'فشل الاتصال بالخادم';
}
