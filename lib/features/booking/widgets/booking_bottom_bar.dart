import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_pickers.dart';

/// Bar under the booking form (`.bkbar`): the chosen day and time on one
/// side, "التالي" on the other.
class BookingBottomBar extends StatelessWidget {
  const BookingBottomBar({
    super.key,
    required this.dateTime,
    required this.enabled,
    required this.onNext,
  });

  /// The chosen day and time; null shows "—".
  final DateTime? dateTime;
  final bool enabled;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final lang = context.languageCode;
    return AppBottomBar(
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          Expanded(
            child: Text(
              dateTime == null
                  ? '—'
                  : '${ArDate.weekdayDayMonth(dateTime!, lang: lang)} · '
                        '${ArDate.time(dateTime!, lang: lang)}',
              style: AppText.bodyStrong.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          AppButton(
            context.l10n.bookingNext,
            dense: true,
            expand: false,
            disabled: !enabled,
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}
