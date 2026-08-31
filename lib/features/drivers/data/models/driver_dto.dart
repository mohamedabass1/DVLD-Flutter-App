import '../../../../core/utils/flexible_num_converter.dart';

class DriverDto {
  final int driverId;
  final int personId;
  final String fullName;
  final String? imagePath;
  final int createdByUserId;

  const DriverDto({
    required this.driverId,
    required this.personId,
    required this.fullName,
    this.imagePath,
    required this.createdByUserId,
  });

  factory DriverDto.fromJson(Map<String, dynamic> json) {
    return DriverDto(
      driverId: FlexibleNum.toInt(json['driverID']),
      personId: FlexibleNum.toInt(json['personID']),
      fullName: json['fullName'] as String? ?? '',
      imagePath: json['imagePath'] as String?,
      createdByUserId: FlexibleNum.toInt(json['createdByUserID']),
    );
  }
}
