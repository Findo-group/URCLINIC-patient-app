import 'package:flutter/material.dart';

import '../../../core/l10n/appointment_patient_text.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ar_date.dart';
import '../../../data/models/appointment.dart';
import 'details_grid.dart';

/// "تفاصيل الموعد" card: date, speciality, doctor, clinic, status, patient.
class AppointmentDetailsCard extends StatelessWidget {
  const AppointmentDetailsCard({super.key, required this.appointment});

  final Appointment appointment;

  Appointment get a => appointment;

  /// Status text and colour (`.blue`, `.green`, `.red`).
  (String, Color) _status(BuildContext context) {
    final copy = context.l10n;
    return switch (a.status) {
      AppointmentStatus.cancelled => (copy.commonCancelledTag, AppColors.red),
      AppointmentStatus.attended => (copy.widgetAttended, AppColors.statusOk),
      AppointmentStatus.noShow => (copy.widgetNoShow, AppColors.statusOk),
      AppointmentStatus.completed => (
        copy.appointmentsCompleted,
        AppColors.statusOk,
      ),
      _ => (copy.commonConfirmed, AppColors.blue),
    };
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final lang = context.languageCode;
    final (statusText, statusColor) = _status(context);
    return DetailsGrid(
      title: copy.appointmentsDetails,
      cells: [
        DetailsCell(
          copy.detailsDateTime,
          '${ArDate.fullDate(a.dateTime, lang: lang)} · '
          '${ArDate.time(a.dateTime, lang: lang)}',
        ),
        if (a.specialty != null)
          DetailsCell(copy.detailsSpeciality, a.specialty!),
        if (a.doctorName != null)
          DetailsCell(copy.detailsDoctor, a.doctorName!),
        DetailsCell(copy.detailsClinic, a.clinicLabel),
        DetailsCell(copy.detailsStatus, statusText, color: statusColor),
        DetailsCell(
          copy.detailsPatient,
          a.dependantLabel(copy) ?? a.patientName,
        ),
      ],
    );
  }
}
