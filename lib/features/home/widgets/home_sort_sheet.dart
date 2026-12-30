import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/app_sort_sheet.dart';
import '../cubit/home_cubit.dart';

/// Opens the "ترتيب حسب" sheet (`O.sort`). Returns the picked sort or null.
Future<HomeSort?> showHomeSortSheet(
  BuildContext context, {
  required HomeSort selected,
}) {
  final copy = context.l10n;
  return showAppSortSheet<HomeSort>(
    context,
    title: copy.homeSortBy,
    selected: selected,
    options: [
      (HomeSort.az, copy.homeSortAz),
      (HomeSort.za, copy.homeSortZa),
      (HomeSort.nearest, copy.homeSortNearest),
      (HomeSort.discounts, copy.commonDiscounts),
    ],
  );
}
