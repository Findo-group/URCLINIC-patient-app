import 'package:equatable/equatable.dart';

import 'clinic.dart';
import 'doctor.dart';
import 'offer.dart';
import 'patient.dart';

/// Choices made in the booking form (E3), carried to the summary (E4)
/// and the success screen (E5).
class BookingDraft extends Equatable {
  const BookingDraft({
    required this.doctor,
    required this.clinic,
    required this.department,
    required this.dateTime,
    required this.patientName,
    this.dependant,
    this.departmentId,
    this.medicalHistory = '',
    this.area,
    this.reportIds = const [],
    this.offer,
  });

  /// Set when booking from an offer.
  final Offer? offer;

  final Doctor doctor;
  final Clinic clinic;

  /// "تقويم الأسنان"
  final String department;

  /// Server id of the department (the booking's `specialityId`).
  final String? departmentId;
  final DateTime dateTime;

  /// Account holder ("مريم تجريبي").
  final String patientName;

  /// Set when booking for a dependant.
  final Dependant? dependant;
  final String medicalHistory;

  /// Area of the branch ("الجابرية"), shown in the summary and the address.
  final String? area;

  /// Reports uploaded for this appointment.
  final List<String> reportIds;

  @override
  List<Object?> get props => [
    doctor,
    clinic,
    dateTime,
    dependant,
    medicalHistory,
    reportIds,
    offer,
  ];
}

/// What POST /appointments sends. [idempotencyKey] stays the same when the
/// same booking is retried, so the server never books it twice.
class BookingRequest extends Equatable {
  const BookingRequest({
    required this.clinicId,
    required this.doctorId,
    required this.dateTime,
    required this.idempotencyKey,
    this.departmentId,
    this.dependantId,
    this.note,
    this.reportIds = const [],
    this.offerId,
  });

  final String? offerId;

  final String clinicId;
  final String doctorId;
  final DateTime dateTime;
  final String idempotencyKey;
  final String? departmentId;

  /// Null = the account holder.
  final String? dependantId;

  /// The medical-history text, sent exactly as typed (null when empty).
  final String? note;

  /// Reports of the same patient to attach (at most 20).
  final List<String> reportIds;

  @override
  List<Object?> get props => [
    clinicId,
    doctorId,
    dateTime,
    idempotencyKey,
    departmentId,
    dependantId,
    note,
    reportIds,
    offerId,
  ];
}

/// Emergency booking choice (F1 sheet), carried to F2 summary / F3 success.
class EmergencyDraft extends Equatable {
  const EmergencyDraft({
    required this.clinic,
    required this.patientName,
    this.dependant,
    this.area,
  });

  final Clinic clinic;

  /// Area of the branch ("الجابرية"), shown in the summary.
  final String? area;

  /// Account holder ("مريم تجريبي").
  final String patientName;

  /// Set when booking for a dependant.
  final Dependant? dependant;

  @override
  List<Object?> get props => [clinic, patientName, dependant];
}

/// The emergency request the server created (F3).
class EmergencyReceipt extends Equatable {
  const EmergencyReceipt({
    required this.number,
    required this.createdAt,
    this.alreadyRequested = false,
  });

  /// "#3057"
  final int number;
  final DateTime createdAt;

  /// The server returned a request that was already open (HTTP 200) instead
  /// of creating a new one.
  final bool alreadyRequested;

  @override
  List<Object?> get props => [number, createdAt, alreadyRequested];
}
