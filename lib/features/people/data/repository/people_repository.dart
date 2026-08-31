import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/date_formatter.dart';
import '../models/person_dto.dart';
import '../models/person_form_data.dart';

/// Wraps every /api/People endpoint (SOP section 0.8), including the
/// multipart create/update/image endpoints (section 0.5).
class PeopleRepository {
  final Dio _dio;
  PeopleRepository({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<ApiResult<List<PersonDto>>> getAll() async {
    try {
      final response = await _dio.get('/api/People');
      final list = (response.data as List)
          .map((e) => PersonDto.fromJson(e as Map<String, dynamic>))
          .toList();
      return ApiSuccess(list);
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<PersonDto>> getById(int id) async {
    try {
      final response = await _dio.get('/api/People/$id');
      return ApiSuccess(
          PersonDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<PersonDto>> getByNationalNo(String nationalNo) async {
    try {
      final response =
          await _dio.get('/api/People/national-number/$nationalNo');
      return ApiSuccess(
          PersonDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<PersonDto>> create(PersonFormData data) async {
    try {
      final formData = FormData.fromMap(await _buildFields(data));
      final response = await _dio.post('/api/People', data: formData);
      return ApiSuccess(
          PersonDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<PersonDto>> update(int id, PersonFormData data) async {
    try {
      final formData = FormData.fromMap(await _buildFields(data));
      final response = await _dio.put('/api/People/$id', data: formData);
      return ApiSuccess(
          PersonDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<void>> delete(int id) async {
    try {
      await _dio.delete('/api/People/$id');
      return const ApiSuccess(null);
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  /// PUT /api/People/{id}/image — replacing the image is mandatory here
  /// (unlike create/update where it's optional).
  Future<ApiResult<PersonDto>> updateImage(int id, XFile imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(bytes, filename: imageFile.name),
      });
      final response = await _dio.put('/api/People/$id/image', data: formData);
      return ApiSuccess(
          PersonDto.fromJson(response.data as Map<String, dynamic>));
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<ApiResult<void>> deleteImage(int id) async {
    try {
      await _dio.delete('/api/People/$id/image');
      return const ApiSuccess(null);
    } on DioException catch (e) {
      return ApiFailure(_msg(e));
    } catch (_) {
      return const ApiFailure('حدث خطأ غير متوقع');
    }
  }

  Future<Map<String, dynamic>> _buildFields(PersonFormData data) async {
    final map = <String, dynamic>{
      'NationalNo': data.nationalNo,
      'FirstName': data.firstName,
      'LastName': data.lastName,
      'CountryID': data.countryId,
      'DateOfBirth': DateFormatter.toApiDate(data.dateOfBirth),
      'Gender': data.gender,
      'Email': data.email,
      'Address': data.address,
    };
    if (data.phone != null && data.phone!.trim().isNotEmpty) {
      map['Phone'] = data.phone;
    }
    if (data.image != null) {
      final bytes = await data.image!.readAsBytes();
      map['image'] = MultipartFile.fromBytes(bytes, filename: data.image!.name);
    }
    return map;
  }

  String _msg(DioException e) => e.error is AppException
      ? (e.error as AppException).message
      : 'فشل الاتصال بالخادم';
}
