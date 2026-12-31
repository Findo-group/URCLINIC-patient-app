import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../core/widgets/offer_detail_rows.dart';
import '../../../data/models/appointment.dart';

/// The offer an appointment was booked with, the same rows as the offer sheet.
class AppointmentOfferCard extends StatelessWidget {
  const AppointmentOfferCard({
    super.key,
    required this.offer,
    required this.clinic,
  });

  final AppointmentOffer offer;
  final String clinic;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          Text(context.l10n.offerDetailsTitle, style: AppText.h2),
          OfferDetailRows(
            clinic: clinic,
            department: offer.department,
            title: offer.title,
            services: offer.services,
            discount: offer.discountLabel,
            isAmount: offer.isAmount,
            from: offer.from,
            to: offer.to,
          ),
        ],
      ),
    );
  }
}
