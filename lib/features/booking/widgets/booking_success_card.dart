import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/booking.dart';

/// E5 rows: patient, clinic, doctor, specialty, date, time, address, number.
class BookingSuccessRows extends StatelessWidget {
  const BookingSuccessRows({
    super.key,
    required this.draft,
    required this.number,
  });

  final BookingDraft draft;
  final int number;

  /// "الجابرية، شارع الخليج" (area first, when it is known).
  String _address(BuildContext context) => [
    ?draft.area,
    if (draft.clinic.address != null) draft.clinic.address!,
  ].join(context.isArabic ? '، ' : ', ');

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final lang = context.languageCode;
    return AppKeyValue([
      (copy.commonPatient, draft.dependant?.displayName ?? draft.patientName),
      (copy.commonClinic, draft.clinic.label),
      (copy.commonDoctor, draft.doctor.name),
      (copy.commonSpecialty, draft.department),
      (copy.bookingDate, ArDate.fullDate(draft.dateTime, lang: lang)),
      (copy.commonTime, ArDate.time(draft.dateTime, lang: lang)),
      (copy.commonAddress, _address(context)),
      (copy.commonAppointmentNo, '#${context.digits(number)}'),
    ]);
  }
}
