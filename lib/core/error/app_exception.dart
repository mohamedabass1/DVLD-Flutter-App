/// Unified exception thrown internally after Dio errors have been parsed.
/// Carries a single, already-Arabic-friendly message ready for display.
class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
