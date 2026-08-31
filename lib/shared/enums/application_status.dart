import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

enum ApplicationStatus {
  pending(1, 'قيد الانتظار'),
  approved(2, 'موافق عليه'),
  rejected(3, 'مرفوض');

  final int value;
  final String labelAr;

  const ApplicationStatus(this.value, this.labelAr);

  /// Parses the `status` field defensively: DVLD.API's OpenAPI schema says
  /// `integer`, but ASP.NET Core sometimes serializes C# enums as their
  /// STRING name (e.g. "Approved") instead of the numeric value, depending
  /// on JSON serializer configuration. This handles both shapes so a
  /// serializer change on the backend doesn't silently break every status
  /// badge (falls back to Pending only if truly unrecognized).
  static ApplicationStatus fromDynamic(dynamic raw) {
    if (raw == null) return ApplicationStatus.pending;

    if (raw is int) {
      return ApplicationStatus.values.firstWhere(
        (s) => s.value == raw,
        orElse: () => ApplicationStatus.pending,
      );
    }

    if (raw is String) {
      // Try numeric string first ("2"), then enum name ("Approved").
      final asInt = int.tryParse(raw);
      if (asInt != null) {
        return ApplicationStatus.values.firstWhere(
          (s) => s.value == asInt,
          orElse: () => ApplicationStatus.pending,
        );
      }
      final normalized = raw.trim().toLowerCase();
      return ApplicationStatus.values.firstWhere(
        (s) => s.name.toLowerCase() == normalized,
        orElse: () => ApplicationStatus.pending,
      );
    }

    return ApplicationStatus.pending;
  }

  // Kept for any existing call sites; delegates to fromDynamic.
  static ApplicationStatus fromInt(int? value) => fromDynamic(value);

  int toJson() => value;

  Color get color {
    switch (this) {
      case ApplicationStatus.pending:
        return AppColors.warning;
      case ApplicationStatus.approved:
        return AppColors.success;
      case ApplicationStatus.rejected:
        return AppColors.error;
    }
  }
}
