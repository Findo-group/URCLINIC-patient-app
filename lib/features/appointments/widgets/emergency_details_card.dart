import 'package:flutter/material.dart';

import '../../../core/l10n/appointment_patient_text.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ar_date.dart';
import '../../../data/models/appointment.dart';
import 'details_grid.dart';

/// Details of an emergency booking (`R.erdone`): number, type, time, patient,
/// clinic and status.
class EmergencyDetailsCard extends StatelessWidget {
  const EmergencyDetailsCard({super.key, required this.appointment});

  final Appointment appointment;

  Appointment get a => appointment;

  (String, Color) _status(BuildContext context) {
    final copy = context.l10n;
    return switch (a.status) {
      AppointmentStatus.arrived => (copy.widgetArrived, AppColors.statusOk),
      AppointmentStatus.notArrived => (copy.widgetNotArrived, AppColors.red),
      _ => (copy.commonGoToClinic, AppColors.red),
    };
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final lang = context.languageCode;
    final (statusText, statusColor) = _status(context);
    return DetailsGrid(
      cells: [
        DetailsCell(copy.detailsBookingNo, '#${context.digits(a.number)}'),
        DetailsCell(
          copy.detailsType,
          copy.commonEmergency,
          color: AppColors.red,
        ),
        DetailsCell(
          copy.detailsBookedAt,
          '${ArDate.fullDate(a.dateTime, lang: lang)} · '
          '${ArDate.time(a.dateTime, lang: lang)}',
        ),
        DetailsCell(
          copy.detailsPatient,
          a.dependantLabel(copy) ?? a.patientName,
        ),
        DetailsCell(copy.detailsClinic, a.clinicLabel),
        DetailsCell(copy.detailsStatus, statusText, color: statusColor),
      ],
    );
  }
}
