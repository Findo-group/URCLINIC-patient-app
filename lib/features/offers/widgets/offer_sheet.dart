import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../core/widgets/app_summary_box.dart';
import '../../../core/widgets/offer_detail_rows.dart';
import '../../../data/models/offer.dart';

/// Shows [offer] in a bottom sheet. "احجز بهذا العرض" goes on to the doctors
/// who can take it.
Future<void> openOffer(BuildContext context, Offer offer) async {
  final book = await showAppSheet<bool>(
    context,
    title: context.l10n.offerDetailsTitle,
    builder: (_) => _OfferDetails(offer: offer),
  );
  if (book != true || !context.mounted) return;
  await context.push(
    '${AppRoutes.doctors}?clinic=${offer.clinicId}'
    '&deptId=${offer.specialityId ?? ''}'
    '&dept=${Uri.encodeComponent(offer.specialty ?? offer.title)}',
    extra: offer,
  );
}

class _OfferDetails extends StatelessWidget {
  const _OfferDetails({required this.offer});

  final Offer offer;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s14,
        children: [
          SummaryBox(
            children: [
              OfferDetailRows(
                clinic: offer.clinicLabel,
                department: offer.specialty,
                title: offer.title,
                services: offer.services,
                discount: offer.discountLabel,
                isAmount: offer.isAmount,
                from: offer.startDate,
                to: offer.endDate,
              ),
            ],
          ),
          AppButton(
            context.l10n.offerBook,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
  }
}
