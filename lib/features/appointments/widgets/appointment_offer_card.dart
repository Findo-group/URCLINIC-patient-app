import 'package:flutter/material.dart';

import '../../../core/l10n/discount_text.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/widgets/app_summary_box.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/appointment.dart';

/// The offer an appointment was booked with, a row per detail.
class AppointmentOfferCard extends StatelessWidget {
  const AppointmentOfferCard({super.key, required this.offer});

  final AppointmentOffer offer;

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final lang = context.languageCode;
    final from = offer.from;
    final to = offer.to;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          Text(copy.offerDetailsTitle, style: AppText.h2),
          Column(
            children: [
              SummaryRow(copy.offerLabel, offer.title),
              SummaryRow(
                copy.offerDiscount,
                discountText(
                  context,
                  value: offer.discountLabel,
                  isAmount: offer.isAmount,
                ),
              ),
              if (offer.services.isNotEmpty)
                SummaryRow(
                  copy.offerServices,
                  offer.services.join(lang == 'ar' ? '، ' : ', '),
                ),
              if (from != null)
                SummaryRow(copy.offerFrom, ArDate.dayMonth(from, lang: lang)),
              if (to != null)
                SummaryRow(copy.offerTo, ArDate.dayMonth(to, lang: lang)),
            ],
          ),
        ],
      ),
    );
  }
}
