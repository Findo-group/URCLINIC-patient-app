import 'package:flutter/material.dart';

import '../../../data/models/appointment.dart';
import '../../l10n/appointment_patient_text.dart';
import '../../l10n/discount_text.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text.dart';
import '../../utils/ar_date.dart';
import '../app_controls.dart';
import '../app_icon.dart';

/// Appointment card (`.acard`) of "مواعيدي": number, date pill, who and
/// where, the status line, and the cancel / contact actions.
class AppointmentCard extends StatelessWidget {
  const AppointmentCard({
    super.key,
    required this.appointment,
    this.onCancel,
    this.onContact,
    this.onTap,
  });

  final Appointment appointment;
  final VoidCallback? onCancel;
  final VoidCallback? onContact;
  final VoidCallback? onTap;

  Appointment get a => appointment;

  /// Status text and its colour; null for a completed one with no status.
  (String, Color)? _status(BuildContext context) {
    final copy = context.l10n;
    return switch (a.status) {
      AppointmentStatus.confirmed => (
        copy.commonConfirmed,
        AppColors.statusInk,
      ),
      AppointmentStatus.attended => (copy.widgetAttended, AppColors.statusOk),
      AppointmentStatus.noShow => (copy.widgetNoShow, AppColors.red),
      AppointmentStatus.cancelled => (copy.commonCancelledTag, AppColors.red),
      AppointmentStatus.goToClinic => (copy.commonGoToClinic, AppColors.red),
      AppointmentStatus.arrived => (copy.widgetArrived, AppColors.statusOk),
      AppointmentStatus.notArrived => (copy.widgetNotArrived, AppColors.red),
      AppointmentStatus.completed => null,
    };
  }

  /// "ألغته العيادة · السبب: …" / "ألغيته أنت" under a cancelled card.
  String? _cancelledBy(BuildContext context) {
    final copy = context.l10n;
    final by = switch (a.cancelledBy) {
      CancelledBy.clinic => copy.commonByClinic,
      CancelledBy.you => copy.commonByYou,
      CancelledBy.accountDeletion => copy.commonByDeletion,
      null => null,
    };
    if (by == null) return null;
    return a.cancelReason == null
        ? by
        : '$by · ${copy.widgetReasonLine(a.cancelReason!)}';
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final lang = context.languageCode;
    final status = _status(context);
    final cancelledBy = _cancelledBy(context);
    final label = a.isEmergency
        ? copy.widgetBookingLabel(context.digits(a.number))
        : copy.commonApptHash(context.digits(a.number));
    final small = AppText.caption;

    final r = BorderRadius.circular(AppRadius.card);
    return Material(
      color: AppColors.card,
      borderRadius: r,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s10,
          children: [
            InkWell(
              borderRadius: r,
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s6,
                children: [
                  Row(
                    spacing: AppSpacing.s8,
                    children: [
                      Text(
                        label,
                        style: AppText.h2.copyWith(
                          fontSize: 16,
                          color: AppColors.blue,
                        ),
                      ),
                      if (a.isEmergency)
                        AppTag(
                          copy.widgetEmergency,
                          tone: AppTagTone.emergency,
                          squared: true,
                        ),
                    ],
                  ),
                  _DatePill(
                    '${ArDate.weekdayDayMonth(a.dateTime, lang: lang)} | '
                    '${ArDate.time(a.dateTime, lang: lang)}',
                  ),
                  if (a.isEmergency)
                    Text(
                      a.clinicLabel,
                      style: AppText.h2.copyWith(
                        fontSize: 17,
                        color: AppColors.ink,
                      ),
                    )
                  else ...[
                    if (a.specialty != null)
                      Text(
                        a.specialty!,
                        style: AppText.h2.copyWith(
                          fontSize: 18,
                          color: AppColors.ink,
                        ),
                      ),
                    Text(
                      a.clinicLabel,
                      style: AppText.body.copyWith(color: AppColors.muted),
                    ),
                    Text(
                      copy.appointmentsInClinic,
                      style: small.copyWith(fontSize: 11.5),
                    ),
                    if (a.doctorName != null)
                      Text.rich(
                        TextSpan(
                          text: copy.appointmentsDoctorLabel,
                          children: [
                            TextSpan(
                              text: a.doctorName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        style: small.copyWith(color: AppColors.ink),
                      ),
                  ],
                  if (a.offer != null)
                    AppTag(
                      '${copy.offerBooked} · '
                      '${discountText(context, value: a.offer!.discountLabel, isAmount: a.offer!.isAmount)}',
                      tone: AppTagTone.warn,
                    ),
                  if (a.dependantName != null)
                    Text(
                      copy.widgetPatientLine(a.dependantLabel(copy)!),
                      style: small,
                    ),
                ],
              ),
            ),
            if (status != null)
              _StatusLine(status: status, emergency: a.isEmergency),
            if (cancelledBy != null)
              _CancelledBy(
                cancelledBy,
                byClinic: a.cancelledBy == CancelledBy.clinic,
              ),
            // Emergency bookings have no actions in the demo.
            if (!a.isEmergency) ...[
              if (a.status == AppointmentStatus.confirmed)
                _CancelButton(label: copy.widgetCancel, onTap: onCancel),
              Align(
                child: _ContactButton(
                  label: copy.commonContactUs,
                  onTap: onContact,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Date and time in a soft pill (`.apill`).
class _DatePill extends StatelessWidget {
  const _DatePill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s14,
      vertical: AppSpacing.s6,
    ),
    decoration: BoxDecoration(
      color: AppColors.apptPill,
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    child: Text(
      text,
      style: AppText.label.copyWith(fontSize: 13.5, color: AppColors.navy),
    ),
  );
}

/// "موعد: مؤكد" under a thin line (`.ast`).
class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.status, required this.emergency});

  final (String, Color) status;
  final bool emergency;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.only(top: AppSpacing.s10),
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: AppColors.fieldLine)),
    ),
    child: Row(
      spacing: AppSpacing.s6,
      children: [
        if (!emergency) ...[
          const AppIcon(AppIcons.calendar, size: 18, color: AppColors.ink),
          Text(context.l10n.appointmentsStatusLabel, style: AppText.body),
        ],
        Text(
          status.$1,
          style: AppText.body.copyWith(
            fontWeight: FontWeight.w700,
            color: status.$2,
          ),
        ),
      ],
    ),
  );
}

/// Who cancelled, and why (`.cby`).
class _CancelledBy extends StatelessWidget {
  const _CancelledBy(this.text, {required this.byClinic});

  final String text;
  final bool byClinic;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s12,
      vertical: AppSpacing.s8,
    ),
    decoration: BoxDecoration(
      color: AppColors.apptPill,
      borderRadius: BorderRadius.circular(AppRadius.tag),
    ),
    child: Text(
      text,
      style: AppText.caption.copyWith(
        color: byClinic ? AppColors.redInk : AppColors.muted,
      ),
    ),
  );
}

/// "إلغاء" (`.cancelbtn`): 48 high, page colour, blue text.
class _CancelButton extends StatelessWidget {
  const _CancelButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.field);
    return Material(
      color: AppColors.page,
      borderRadius: r,
      child: InkWell(
        borderRadius: r,
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Center(
            child: Text(
              label,
              style: AppText.button.copyWith(
                fontSize: 16,
                color: AppColors.blue,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "تواصل معنا" (`.wabtn`): small outlined button with a phone icon.
class _ContactButton extends StatelessWidget {
  const _ContactButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.tag);
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: r,
        side: const BorderSide(color: AppColors.chipLine),
      ),
      child: InkWell(
        borderRadius: r,
        onTap: onTap,
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.s6,
            children: [
              const AppIcon(AppIcons.phone, size: 16, color: AppColors.green),
              Text(
                label,
                style: AppText.label.copyWith(
                  fontSize: 13,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
