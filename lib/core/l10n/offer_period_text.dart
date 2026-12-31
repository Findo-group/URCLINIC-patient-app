import 'package:flutter/widgets.dart';

import '../utils/ar_date.dart';
import 'l10n.dart';

/// "من ١ يناير إلى ٢٥ يناير", "حتى ٢٥ يناير" without a start; null without
/// either day.
String? offerPeriodText(BuildContext context, DateTime? from, DateTime? to) {
  final copy = context.l10n;
  String day(DateTime d) => ArDate.dayMonth(d, lang: context.languageCode);
  if (from != null && to != null) return copy.offerRange(day(from), day(to));
  if (to != null) return copy.offerUntil(day(to));
  return from == null ? null : copy.offerSince(day(from));
}
