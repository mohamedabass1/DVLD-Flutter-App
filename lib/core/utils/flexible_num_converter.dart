/// DVLD.API's OpenAPI schema declares numeric fields (IDs, prices) as a
/// dual type `["integer", "string"]` — a common artifact of ASP.NET Core
/// OpenAPI generators. In practice the API returns real numbers today, but
/// to avoid crashes if that ever changes, every model in this app parses
/// numeric fields through these helpers instead of casting directly.
///
/// See SOP section 0.6.
class FlexibleNum {
  FlexibleNum._();

  /// Parses a required int field from either a num or a numeric string.
  static int toInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? (double.tryParse(value)?.toInt() ?? fallback);
    return fallback;
  }

  /// Parses an optional/nullable int field.
  static int? toIntOrNull(dynamic value) {
    if (value == null) return null;
    return toInt(value);
  }

  /// Parses a required double field (used for fees/prices).
  static double toDouble(dynamic value, {double fallback = 0}) {
    if (value == null) return fallback;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? fallback;
    return fallback;
  }

  static double? toDoubleOrNull(dynamic value) {
    if (value == null) return null;
    return toDouble(value);
  }
}
