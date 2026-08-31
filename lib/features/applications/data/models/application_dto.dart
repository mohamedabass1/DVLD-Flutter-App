import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/flexible_num_converter.dart';
import '../../../../shared/enums/application_status.dart';

class ApplicationDto {
  final int applicationId;
  final int personId;
  final String applicantName;
  final int licenseClassId;
  final String licenseClassName;
  final DateTime? applicationDate;
  final double applicationFees;
  final ApplicationStatus status;

  const ApplicationDto({
    required this.applicationId,
    required this.personId,
    required this.applicantName,
    required this.licenseClassId,
    required this.licenseClassName,
    required this.applicationDate,
    required this.applicationFees,
    required this.status,
  });

  factory ApplicationDto.fromJson(Map<String, dynamic> json) {
    return ApplicationDto(
      applicationId: FlexibleNum.toInt(json['applicationID']),
      personId: FlexibleNum.toInt(json['personID']),
      applicantName: json['applicantName'] as String? ?? '',
      licenseClassId: FlexibleNum.toInt(json['licenseClassID']),
      licenseClassName: json['licenseClassName'] as String? ?? '',
      applicationDate:
          DateFormatter.parseIso(json['applicationDate'] as String?),
      applicationFees: FlexibleNum.toDouble(json['applicationFees']),
      status: ApplicationStatus.fromDynamic(json['status']),
    );
  }
}
