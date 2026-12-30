import 'civil_country.dart';

enum Gender { male, female }

class RegisterParams {
  const RegisterParams({
    required this.firstName,
    required this.middleName,
    required this.familyName,
    required this.gender,
    required this.birthDate,
    required this.civilId,
    this.civilCountry = CivilCountry.kw,
    required this.email,
    required this.password,
    required this.phone,
    required this.acceptTerms,
  });

  final String firstName, middleName, familyName;

  /// 'female' or 'male'
  final String gender;
  final DateTime birthDate;

  /// Western digits, [CivilCountry.digits] long.
  final String civilId;
  final CivilCountry civilCountry;
  final String email, password, phone;
  final bool acceptTerms;
}
