import '../../../../core/utils/flexible_num_converter.dart';

class DashboardDto {
  final int totalPeople;
  final int totalDrivers;
  final int totalUsers;
  final int totalApplications;
  final int pendingApplications;
  final int approvedApplications;
  final int rejectedApplications;
  final int totalLicenses;
  final int activeLicenses;
  final int inactiveLicenses;

  const DashboardDto({
    required this.totalPeople,
    required this.totalDrivers,
    required this.totalUsers,
    required this.totalApplications,
    required this.pendingApplications,
    required this.approvedApplications,
    required this.rejectedApplications,
    required this.totalLicenses,
    required this.activeLicenses,
    required this.inactiveLicenses,
  });

  factory DashboardDto.fromJson(Map<String, dynamic> json) {
    return DashboardDto(
      totalPeople: FlexibleNum.toInt(json['totalPeople']),
      totalDrivers: FlexibleNum.toInt(json['totalDrivers']),
      totalUsers: FlexibleNum.toInt(json['totalUsers']),
      totalApplications: FlexibleNum.toInt(json['totalApplications']),
      pendingApplications: FlexibleNum.toInt(json['pendingApplications']),
      approvedApplications: FlexibleNum.toInt(json['approvedApplications']),
      rejectedApplications: FlexibleNum.toInt(json['rejectedApplications']),
      totalLicenses: FlexibleNum.toInt(json['totalLicenses']),
      activeLicenses: FlexibleNum.toInt(json['activeLicenses']),
      inactiveLicenses: FlexibleNum.toInt(json['inactiveLicenses']),
    );
  }
}
