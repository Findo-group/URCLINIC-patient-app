import 'package:flutter/widgets.dart';

import '../utils/phone_validation.dart';
import 'l10n.dart';

/// Localized message for a phone number that failed [validateKuwaitPhone].
extension PhoneIssueText on PhoneIssue {
  String message(BuildContext context) {
    final copy = context.l10n;
    return switch (this) {
      PhoneIssue.required => copy.authFieldRequired,
      PhoneIssue.notDigits => copy.authPhoneInvalid,
      PhoneIssue.wrongLength => copy.authPhoneLength(
        context.digits(kuwaitPhoneDigits),
      ),
    };
  }
}
