import 'package:flutter/widgets.dart';

import '../utils/arabic_digits.dart';
import 'l10n.dart';

/// "٢٠٪ خصم" for a percent, "٧٫٥ د.ك خصم" for dinars.
String discountText(
  BuildContext context, {
  required String value,
  required bool isAmount,
}) {
  final shown = context.isArabic ? value.replaceAll('.', '٫').arDigits : value;
  final copy = context.l10n;
  return isAmount
      ? '$shown ${copy.widgetAmountDiscount}'
      : '${copy.widgetPercent(shown)} ${copy.widgetDiscount}';
}
