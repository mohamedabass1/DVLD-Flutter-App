import 'package:intl/intl.dart';

/// Centralized date parsing/formatting for API <-> UI conversions.
class DateFormatter {
  DateFormatter._();

  static final DateFormat _display = DateFormat('dd/MM/yyyy');
  static final DateFormat _apiDate = DateFormat('yyyy-MM-dd');

  /// Parses an ISO-8601 date/datetime string coming from the API.
  /// Returns null if the value is null/empty/unparseable instead of throwing,
  /// so a single malformed date never crashes a whole list screen.
  static DateTime? parseIso(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return DateTime.tryParse(value);
  }

  /// Formats a DateTime for display in the UI (dd/MM/yyyy).
  static String display(DateTime? date) {
    if (date == null) return '—';
    return _display.format(date);
  }

  /// Formats a DateTime as yyyy-MM-dd for sending to the API.
  static String toApiDate(DateTime date) => _apiDate.format(date);

  /// True if [expirationDate] is before "now".
  static bool isExpired(DateTime? expirationDate) {
    if (expirationDate == null) return false;
    return expirationDate.isBefore(DateTime.now());
  }
}
