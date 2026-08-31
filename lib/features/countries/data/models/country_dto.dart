import '../../../../core/utils/flexible_num_converter.dart';

class CountryDto {
  final int countryId;
  final String countryName;

  const CountryDto({required this.countryId, required this.countryName});

  factory CountryDto.fromJson(Map<String, dynamic> json) {
    return CountryDto(
      countryId: FlexibleNum.toInt(json['countryID']),
      countryName: json['countryName'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'countryID': countryId, 'countryName': countryName};
}
