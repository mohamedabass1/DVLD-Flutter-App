import '../../../../core/utils/flexible_num_converter.dart';

/// Returned by POST /api/Users/login.
/// NOTE: no token field exists — see auth_interceptor.dart for context.
class LoginResponseDto {
  final int userId;
  final int personId;
  final String username;
  final String fullName;
  final bool isActive;

  const LoginResponseDto({
    required this.userId,
    required this.personId,
    required this.username,
    required this.fullName,
    required this.isActive,
  });

  factory LoginResponseDto.fromJson(Map<String, dynamic> json) {
    return LoginResponseDto(
      userId: FlexibleNum.toInt(json['userID']),
      personId: FlexibleNum.toInt(json['personID']),
      username: json['username'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'userID': userId,
        'personID': personId,
        'username': username,
        'fullName': fullName,
        'isActive': isActive,
      };
}
