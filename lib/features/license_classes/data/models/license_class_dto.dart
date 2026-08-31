import '../../../../core/utils/flexible_num_converter.dart';

class LicenseClassDto {
  final int licenseClassId;
  final String className;
  final String? description;
  final double fees;
  final int validityYears;

  const LicenseClassDto({
    required this.licenseClassId,
    required this.className,
    this.description,
    required this.fees,
    required this.validityYears,
  });

  factory LicenseClassDto.fromJson(Map<String, dynamic> json) {
    return LicenseClassDto(
      licenseClassId: FlexibleNum.toInt(json['licenseClassID']),
      className: json['className'] as String? ?? '',
      description: json['description'] as String?,
      fees: FlexibleNum.toDouble(json['fees']),
      validityYears: FlexibleNum.toInt(json['validityYears']),
    );
  }

  Map<String, dynamic> toJson() => {
        'licenseClassID': licenseClassId,
        'className': className,
        'description': description,
        'fees': fees,
        'validityYears': validityYears,
      };
}
