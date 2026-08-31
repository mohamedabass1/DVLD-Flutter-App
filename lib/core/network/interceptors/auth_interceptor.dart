import 'package:dio/dio.dart';

/// ⚠️ IMPORTANT SECURITY NOTE (see SOP section 0.2):
///
/// DVLD.API currently has NO authentication mechanism at all:
///   - No JWT / Bearer token is issued by POST /api/Users/login.
///   - `securitySchemes` is empty in the OpenAPI spec.
///   - No `[Authorize]` / `AddAuthentication` is wired up in Program.cs.
///
/// Every endpoint is effectively open right now. Login only establishes a
/// LOCAL client-side session (the LoginResponseDto is cached via
/// flutter_secure_storage in AuthRepository) — it grants no real server-side
/// protection.
///
/// This interceptor intentionally does NOT attach any Authorization header
/// today, because the backend does not check for one. It exists as a ready
/// slot so that once the backend team adds real token-based auth, enabling
///
/// POST /api/Users/login, read it from secure storage here and attach:
///   options.headers['Authorization'] = 'Bearer $token';
class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Intentionally left empty — see class doc comment above.
    handler.next(options);
  }
}
