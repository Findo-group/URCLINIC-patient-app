import 'package:flutter/material.dart';

import '../l10n/discount_text.dart';
import '../l10n/l10n.dart';
import '../l10n/offer_period_text.dart';
import '../theme/app_colors.dart';
import 'app_summary_box.dart';

/// The details of an offer: clinic, department, services, discount and the
/// days it runs. An offer the clinic typed itself has no department, so its
/// own words take that row.
class OfferDetailRows extends StatelessWidget {
  const OfferDetailRows({
    super.key,
    required this.clinic,
    required this.title,
    required this.discount,
    required this.isAmount,
    this.department,
    this.services = const [],
    this.from,
    this.to,
  });

  final String clinic;
  final String title;
  final String discount;
  final bool isAmount;
  final String? department;
  final List<String> services;
  final DateTime? from;
  final DateTime? to;

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final period = offerPeriodText(context, from, to);
    return Column(
      children: [
        SummaryRow(copy.bookingSumClinic, clinic),
        if (department != null)
          SummaryRow(copy.bookingSumDepartment, department!)
        else if (title.isNotEmpty)
          SummaryRow(copy.offerLabel, title),
        if (services.isNotEmpty)
          ExpandableSummaryRow(
            copy.offerServices,
            services.join(context.isArabic ? '، ' : ', '),
          ),
        SummaryRow(
          copy.offerDiscount,
          discountText(context, value: discount, isAmount: isAmount),
          valueColor: AppColors.green,
        ),
        if (period != null) SummaryRow(copy.offerPeriod, period),
      ],
    );
  }
}
