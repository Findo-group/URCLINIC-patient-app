import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/appointment.dart';

/// "سبب الإلغاء (من العيادة)" (`.reasonbox`).
class CancelReasonBox extends StatelessWidget {
  const CancelReasonBox({super.key, required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s14,
      vertical: AppSpacing.s12,
    ),
    decoration: BoxDecoration(
      color: AppColors.apptPill,
      borderRadius: BorderRadius.circular(AppRadius.field),
    ),
    child: Text.rich(
      TextSpan(
        text: '${context.l10n.detailsCancelReason} ',
        style: const TextStyle(fontWeight: FontWeight.w700),
        children: [
          TextSpan(
            text: reason,
            style: const TextStyle(fontWeight: FontWeight.w400),
          ),
        ],
      ),
      style: AppText.body.copyWith(fontSize: 13.5, color: AppColors.redInk),
    ),
  );
}

/// The medical history the patient wrote when booking.
class MedicalHistoryCard extends StatelessWidget {
  const MedicalHistoryCard({super.key, required this.history});

  final String history;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s6,
      children: [
        Text(
          context.l10n.detailsHistory,
          style: AppText.caption.copyWith(fontSize: 11.5),
        ),
        Text(history, style: AppText.body),
      ],
    ),
  );
}

/// Attached report (`.repchip`): file icon and name. It only displays, like
/// the demo; the server will send the appointment's own reports later
/// (BACKEND_REQUESTS_ROUND_3.md, item 7).
class ReportChip extends StatelessWidget {
  const ReportChip({super.key, required this.report});

  final AppointmentReport report;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s10,
      vertical: AppSpacing.s8,
    ),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.field),
      border: Border.all(color: AppColors.chipLine),
    ),
    child: Row(
      spacing: AppSpacing.s10,
      children: [
        const AppIcon(AppIcons.file, size: 20, color: AppColors.blue),
        Expanded(
          child: Text(
            report.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.body.copyWith(fontSize: 13),
          ),
        ),
      ],
    ),
  );
}
