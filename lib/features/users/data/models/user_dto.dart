import '../../../../core/utils/flexible_num_converter.dart';

class UserDto {
  final int userId;
  final int personId;
  final String fullName;
  final String username;
  final bool isActive;

  const UserDto({
    required this.userId,
    required this.personId,
    required this.fullName,
    required this.username,
    required this.isActive,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) {
    return UserDto(
      userId: FlexibleNum.toInt(json['userID']),
      personId: FlexibleNum.toInt(json['personID']),
      fullName: json['fullName'] as String? ?? '',
      username: json['username'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? false,
    );
  }
}
