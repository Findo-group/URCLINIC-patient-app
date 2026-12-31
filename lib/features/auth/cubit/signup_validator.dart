import '../../../core/utils/phone_validation.dart';
import '../../../data/models/civil_country.dart';

/// In form order: the view scrolls to the first one with an error.
enum SignupField {
  firstName,
  middleName,
  familyName,
  civilId,
  email,
  birthDate,
  phone,
  gender,
  password,
  terms,
}

/// Why a field failed validation. The view turns it into localized text.
enum SignupIssue {
  required,
  civilId,
  email,
  phone,

  /// Digits only, but not the 8 digits of a Kuwait number.
  phoneLength,

  /// Not a number that starts like a Kuwait mobile.
  phoneMobile,

  /// A new email and a new phone in one save.
  oneContact,
  passwordTooShort,
  terms,

  /// Reported by the server: already registered.
  taken,
}

abstract final class SignupValidator {
  static final _digits = RegExp(r'^\d+$');
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Returns the issue for each invalid field.
  static Map<SignupField, SignupIssue> validate({
    required String firstName,
    required String middleName,
    required String familyName,
    required String civilId,
    CivilCountry civilCountry = CivilCountry.kw,
    required String email,
    required String phone,
    required String password,
    required DateTime? birthDate,
    required bool hasGender,
    required bool agreed,
    bool requirePassword = true,
  }) {
    const required = SignupIssue.required;

    SignupIssue? check(
      String value,
      bool Function(String) isValid,
      SignupIssue issue,
    ) {
      if (value.isEmpty) return required;
      return isValid(value) ? null : issue;
    }

    final results = <SignupField, SignupIssue?>{
      SignupField.firstName: firstName.trim().isEmpty ? required : null,
      SignupField.middleName: middleName.trim().isEmpty ? required : null,
      SignupField.familyName: familyName.trim().isEmpty ? required : null,
      SignupField.civilId: check(
        civilId.trim(),
        (v) => v.length == civilCountry.digits && _digits.hasMatch(v),
        SignupIssue.civilId,
      ),
      SignupField.email: check(
        email.trim(),
        _email.hasMatch,
        SignupIssue.email,
      ),
      SignupField.phone: switch (validateKuwaitPhone(phone)) {
        null => null,
        PhoneIssue.required => required,
        PhoneIssue.notDigits => SignupIssue.phone,
        PhoneIssue.wrongLength => SignupIssue.phoneLength,
      },
      SignupField.password: requirePassword
          ? check(password, (v) => v.length >= 8, SignupIssue.passwordTooShort)
          : null,
      SignupField.birthDate: birthDate == null ? required : null,
      SignupField.gender: hasGender ? null : required,
      SignupField.terms: agreed ? null : SignupIssue.terms,
    };

    return {
      for (final entry in results.entries)
        if (entry.value != null) entry.key: entry.value!,
    };
  }
}
