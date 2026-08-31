import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/flexible_num_converter.dart';

class LicenseDto {
  final int licenseId;
  final String licenseNo;
  final int driverId;
  final String driverName;
  final String licenseClass;
  final String? imagePath;
  final DateTime? issueDate;
  final DateTime? expirationDate;
  final bool isActive;

  const LicenseDto({
    required this.licenseId,
    required this.licenseNo,
    required this.driverId,
    required this.driverName,
    required this.licenseClass,
    this.imagePath,
    required this.issueDate,
    required this.expirationDate,
    required this.isActive,
  });

  factory LicenseDto.fromJson(Map<String, dynamic> json) {
    return LicenseDto(
      licenseId: FlexibleNum.toInt(json['licenseID']),
      licenseNo: json['licenseNo']?.toString() ?? '',
      driverId: FlexibleNum.toInt(json['driverID']),
      driverName: json['driverName'] as String? ?? '',
      licenseClass: json['licenseClass'] as String? ?? '',
      imagePath: json['imagePath'] as String?,
      issueDate: DateFormatter.parseIso(json['issueDate'] as String?),
      expirationDate: DateFormatter.parseIso(json['expirationDate'] as String?),
      isActive: json['isActive'] as bool? ?? false,
    );
  }
}
