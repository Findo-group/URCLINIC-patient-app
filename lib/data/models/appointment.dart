import 'package:equatable/equatable.dart';

import 'offer.dart';
import 'patient.dart';

enum AppointmentStatus {
  /// "مؤكد"
  confirmed,

  /// Emergency: "توجّه للعيادة"
  goToClinic,

  /// Completed with no status tag.
  completed,

  /// "تم الحضور"
  attended,

  /// "لم يتم الحضور"
  noShow,

  /// Emergency: "وصل"
  arrived,

  /// Emergency: "ما وصل"
  notArrived,

  /// "ملغي"
  cancelled,
}

enum CancelledBy {
  /// "ألغته العيادة"
  clinic,

  /// "ألغيته أنت"
  you,

  /// "انلغى بسبب حذف الحساب"
  accountDeletion,
}

enum AppointmentsTab { upcoming, completed, cancelled }

/// A medical report attached to an appointment (name only: the demo shows it
/// without opening it).
class AppointmentReport extends Equatable {
  const AppointmentReport({required this.id, required this.name});

  final int id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

/// The offer an appointment was booked with, as it was at booking time.
class AppointmentOffer extends Equatable {
  const AppointmentOffer({
    required this.title,
    required this.discount,
    this.department,
    this.isAmount = false,
    this.services = const [],
    this.from,
    this.to,
  });

  /// The department's name, else the clinic's own words.
  final String title;

  /// Null for an offer the clinic typed itself.
  final String? department;

  /// A percent, or Kuwaiti dinars when [isAmount].
  final double discount;
  final bool isAmount;
  final List<String> services;
  final DateTime? from;
  final DateTime? to;

  String get discountLabel => formatDiscount(discount);

  @override
  List<Object?> get props => [
    title,
    department,
    discount,
    isAmount,
    services,
    from,
    to,
  ];
}

class Appointment extends Equatable {
  const Appointment({
    required this.number,
    required this.dateTime,
    required this.clinicLabel,
    required this.status,
    this.isEmergency = false,
    this.doctorName,
    this.specialty,
    this.area,
    this.clinicPhone,
    this.patientName = 'مريم تجريبي',
    this.dependantName,
    this.holderName,
    this.relationship,
    this.offer,
    this.cancelledBy,
    this.cancelReason,
    this.history,
    this.reports = const [],
    this.mapsUrl,
  });

  final int number;
  final bool isEmergency;
  final DateTime dateTime;
  final String clinicLabel;
  final String? doctorName;
  final String? specialty;
  final String? area;

  /// Branch phone, used by "تواصل معنا".
  final String? clinicPhone;

  /// Account holder name.
  final String patientName;

  /// Set when the appointment is for a dependant.
  final String? dependantName;

  /// Account holder name, sent as `patient.holder` when the patient is a
  /// dependant.
  final String? holderName;

  /// What the dependant is to the account holder; null for the holder.
  final Relationship? relationship;

  /// Null for a usual booking and for emergencies.
  final AppointmentOffer? offer;
  final AppointmentStatus status;
  final CancelledBy? cancelledBy;
  final String? cancelReason;

  /// The medical history the patient wrote when booking.
  final String? history;

  /// Reports of this appointment. Empty until the server sends them
  /// (BACKEND_REQUESTS_ROUND_3.md, item 7).
  final List<AppointmentReport> reports;

  /// Google Maps link of the branch.
  final String? mapsUrl;

  bool get isForDependant => dependantName != null;

  /// The same appointment with another [status].
  Appointment withStatus(AppointmentStatus status) => Appointment(
    number: number,
    dateTime: dateTime,
    clinicLabel: clinicLabel,
    status: status,
    isEmergency: isEmergency,
    doctorName: doctorName,
    specialty: specialty,
    area: area,
    clinicPhone: clinicPhone,
    patientName: patientName,
    dependantName: dependantName,
    holderName: holderName,
    relationship: relationship,
    offer: offer,
    cancelledBy: cancelledBy,
    cancelReason: cancelReason,
    history: history,
    reports: reports,
    mapsUrl: mapsUrl,
  );

  @override
  List<Object?> get props => [
    number,
    status,
    isEmergency,
    dateTime,
    clinicLabel,
    doctorName,
    specialty,
    area,
    clinicPhone,
    patientName,
    dependantName,
    holderName,
    relationship,
    offer,
    cancelledBy,
    cancelReason,
    history,
    reports,
    mapsUrl,
  ];
}
