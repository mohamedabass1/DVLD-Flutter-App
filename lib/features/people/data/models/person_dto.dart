import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/flexible_num_converter.dart';
import '../../../../shared/enums/gender.dart';

class PersonDto {
  final int personId;
  final String nationalNo;
  final String firstName;
  final String lastName;
  final String countryName;
  final DateTime? dateOfBirth;
  final Gender gender;
  final String? phone;
  final String email;
  final String address;
  final String? imagePath;

  const PersonDto({
    required this.personId,
    required this.nationalNo,
    required this.firstName,
    required this.lastName,
    required this.countryName,
    required this.dateOfBirth,
    required this.gender,
    this.phone,
    required this.email,
    required this.address,
    this.imagePath,
  });

  String get fullName => '$firstName $lastName';

  factory PersonDto.fromJson(Map<String, dynamic> json) {
    return PersonDto(
      personId: FlexibleNum.toInt(json['personID']),
      nationalNo: json['nationalNo'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      countryName: json['countryName'] as String? ?? '',
      dateOfBirth: DateFormatter.parseIso(json['dateOfBirth'] as String?),
      gender: Gender.fromInt(FlexibleNum.toIntOrNull(json['gender'])),
      phone: json['phone'] as String?,
      email: json['email'] as String? ?? '',
      address: json['address'] as String? ?? '',
      imagePath: json['imagePath'] as String?,
    );
  }
}
