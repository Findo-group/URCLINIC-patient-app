import 'package:flutter/widgets.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/phone_validation.dart';
import '../../../core/widgets/app_civil_id_field.dart';
import '../../../data/models/civil_country.dart';
import '../cubit/signup_cubit.dart';
import '../cubit/signup_validator.dart';

/// Localized message for [issue] on [field]. Shared by the signup form and
/// the edit profile form.
String signupIssueText(
  BuildContext context,
  SignupField field,
  SignupIssue issue,
  CivilCountry civilCountry,
) {
  final copy = context.l10n;
  return switch (issue) {
    SignupIssue.required => copy.authFieldRequired,
    SignupIssue.civilId => copy.authCivilIdLength(
      civilCountry.name(copy),
      civilDigitsText(context, civilCountry),
    ),
    SignupIssue.email => copy.authEmailInvalid,
    SignupIssue.phone => copy.authPhoneInvalid,
    SignupIssue.phoneLength => copy.authPhoneLength(
      context.digits(kuwaitPhoneDigits),
    ),
    SignupIssue.phoneMobile => copy.authPhoneMobile,
    SignupIssue.oneContact => copy.profileOneContact,
    SignupIssue.passwordTooShort => copy.authPasswordTooShort,
    SignupIssue.terms => copy.authTermsRequired,
    SignupIssue.taken => switch (field) {
      SignupField.email => copy.authEmailTaken,
      SignupField.phone => copy.authPhoneTaken,
      SignupField.civilId => copy.authCivilIdTaken,
      _ => copy.errorsAccountExists,
    },
  };
}

/// Turns the cubit's validation results into localized field messages.
extension SignupStateErrors on SignupState {
  /// Message for [field], or null when it is valid.
  String? errorFor(SignupField field, BuildContext context) {
    final issue = errors[field];
    if (issue == null) return null;
    return signupIssueText(context, field, issue, civilCountry);
  }
}
