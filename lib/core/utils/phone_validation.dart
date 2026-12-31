import 'arabic_digits.dart';

/// Why a phone number failed validation.
enum PhoneIssue { required, notDigits, wrongLength }

/// Kuwait numbers (+965) have 8 digits.
const kuwaitPhoneDigits = 8;

/// Checks a Kuwait phone number typed in western or Arabic-Indic digits.
/// Returns null when it is valid.
PhoneIssue? validateKuwaitPhone(String input) {
  final phone = input.trim().westernDigits;
  if (phone.isEmpty) return PhoneIssue.required;
  if (!RegExp(r'^\d+$').hasMatch(phone)) return PhoneIssue.notDigits;
  if (phone.length != kuwaitPhoneDigits) return PhoneIssue.wrongLength;
  return null;
}

/// A Kuwait mobile number, the only kind a phone can be changed to.
bool isKuwaitMobile(String input) =>
    RegExp(r'^(41|[569]\d)\d{6}$').hasMatch(input.trim().westernDigits);

/// The 8 local digits of a stored number: drops spaces, "+" and the 965 code.
String kuwaitLocalPhone(String stored) {
  final digits = stored.westernDigits.replaceAll(RegExp(r'\D'), '');
  return digits.length == kuwaitPhoneDigits + 3 && digits.startsWith('965')
      ? digits.substring(3)
      : digits;
}
