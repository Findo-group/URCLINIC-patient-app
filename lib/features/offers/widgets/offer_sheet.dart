import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/discount_text.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../core/widgets/app_summary_box.dart';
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
    final copy = context.l10n;
    final lang = context.languageCode;
    final start = offer.startDate;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s14,
        children: [
          SummaryBox(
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
              SummaryRow(copy.bookingSumClinic, offer.clinicLabel),
              if (start != null)
                SummaryRow(copy.offerFrom, ArDate.dayMonth(start, lang: lang)),
              SummaryRow(
                copy.offerTo,
                ArDate.dayMonth(offer.endDate, lang: lang),
              ),
            ],
          ),
          AppButton(
            copy.offerBook,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
  }
}
