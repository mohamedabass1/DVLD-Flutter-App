import 'package:dio/dio.dart';

/// Parses errors coming from DVLD.API.
///
/// DVLD.API returns errors in TWO different shapes (see SOP section 0.3):
///
/// 1) Business-logic errors (thrown from Services, caught by ExceptionMiddleware):
///    { "success": false, "message": "..." }
///
/// 2) Model validation errors (FluentValidation auto-validation, returned by
///    ASP.NET Core BEFORE reaching the controller) as a standard
///    ValidationProblemDetails:
///    {
///      "type": "...", "title": "...", "status": 400,
///      "errors": { "FieldName": ["message1", "message2"] }
///    }
///
/// This parser tries, in order: message -> errors -> title/detail -> generic
/// fallback. It never surfaces raw stack traces or technical text to the UI.
class ApiErrorParser {
  ApiErrorParser._();

  static const String genericFallback = 'حدث خطأ غير متوقع. الرجاء المحاولة لاحقًا.';
  static const String noConnectionMessage =
      'تعذر الاتصال بالخادم. تحقّق من اتصالك بالإنترنت أو من عنوان الخادم.';
  static const String timeoutMessage = 'انتهت مهلة الاتصال بالخادم. حاول مرة أخرى.';

  static String parse(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return timeoutMessage;
      case DioExceptionType.connectionError:
        return noConnectionMessage;
      case DioExceptionType.cancel:
        return 'تم إلغاء الطلب.';
      case DioExceptionType.badCertificate:
        return noConnectionMessage;
      case DioExceptionType.badResponse:
        return _parseResponseBody(error.response?.data) ?? genericFallback;
      case DioExceptionType.unknown:
        return _parseResponseBody(error.response?.data) ?? genericFallback;
      case DioExceptionType.transformTimeout:
        throw UnimplementedError();
    }
  }

  /// Tries to extract a human-readable message from a decoded response body.
  /// Body may already be a Map (Dio auto-decodes JSON), or a raw String.
  static String? _parseResponseBody(dynamic data) {
    Map<String, dynamic>? body;

    if (data is Map<String, dynamic>) {
      body = data;
    } else if (data is String) {
      // Body wasn't JSON (e.g. plain-text 500), just return it if short/safe.
      return data.trim().isEmpty ? null : genericFallback;
    }

    if (body == null) return null;

    // Shape 1: { success: false, message: "..." }
    final message = body['message'];
    if (message is String && message.trim().isNotEmpty) {
      return message;
    }

    // Shape 2: ValidationProblemDetails { errors: { field: [msgs] } }
    final errors = body['errors'];
    if (errors is Map) {
      final allMessages = <String>[];
      for (final entry in errors.entries) {
        final value = entry.value;
        if (value is List) {
          allMessages.addAll(value.map((e) => e.toString()));
        } else if (value != null) {
          allMessages.add(value.toString());
        }
      }
      if (allMessages.isNotEmpty) {
        return allMessages.join('\n');
      }
    }

    // Fallback to title/detail (ProblemDetails)
    final detail = body['detail'];
    if (detail is String && detail.trim().isNotEmpty) return detail;

    final title = body['title'];
    if (title is String && title.trim().isNotEmpty) return title;

    return null;
  }
}
