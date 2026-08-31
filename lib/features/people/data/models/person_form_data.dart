import 'package:image_picker/image_picker.dart';

/// Payload shape for creating/updating a Person, matching the multipart
/// fields DVLD.API expects (see SOP section 0.5): NationalNo, FirstName,
/// LastName, CountryID, DateOfBirth, Gender, Phone, Email, Address + image.
///
/// Kept separate from PersonDto because the multipart request shape differs
/// from the JSON response shape (CountryID vs countryName, for example).
///
/// NOTE: uses image_picker's [XFile] instead of dart:io's [File]. `File` is
/// NOT supported on Flutter Web (Image.file / File I/O both throw there).
/// XFile + readAsBytes() works uniformly across mobile, desktop, and web.
class PersonFormData {
  final String nationalNo;
  final String firstName;
  final String lastName;
  final int countryId;
  final DateTime dateOfBirth;
  final int gender;
  final String? phone;
  final String email;
  final String address;
  final XFile? image;

  const PersonFormData({
    required this.nationalNo,
    required this.firstName,
    required this.lastName,
    required this.countryId,
    required this.dateOfBirth,
    required this.gender,
    this.phone,
    required this.email,
    required this.address,
    this.image,
  });
}
