import 'package:equatable/equatable.dart';

import '../../../data/models/appointment.dart';

/// G1 filter: patient, doctor and clinic (`O.apfilter`). `null` = "الكل".
///
/// Values are the texts shown on the cards, so the filter works on the list
/// that is loaded; the server filters (F1 in BACKEND_FILTERS.md) will replace
/// it with ids.
class AppointmentFilter extends Equatable {
  const AppointmentFilter({this.patient, this.doctor, this.clinic});

  /// [patient] value for the account holder ("أنا").
  static const me = '\u0000me';

  final String? patient;
  final String? doctor;
  final String? clinic;

  /// Number shown in "فلتر (n)".
  int get activeCount =>
      (patient == null ? 0 : 1) +
      (doctor == null ? 0 : 1) +
      (clinic == null ? 0 : 1);

  bool get isActive => activeCount > 0;

  bool matches(Appointment a) =>
      (patient == null || patient == (a.dependantName ?? me)) &&
      (doctor == null || a.doctorName == doctor) &&
      (clinic == null || a.clinicLabel == clinic);

  AppointmentFilter withPatient(String? v) =>
      AppointmentFilter(patient: v, doctor: doctor, clinic: clinic);
  AppointmentFilter withDoctor(String? v) =>
      AppointmentFilter(patient: patient, doctor: v, clinic: clinic);
  AppointmentFilter withClinic(String? v) =>
      AppointmentFilter(patient: patient, doctor: doctor, clinic: v);

  @override
  List<Object?> get props => [patient, doctor, clinic];
}

/// What the filter sheet can choose from: taken from the loaded list.
class AppointmentFilterOptions extends Equatable {
  const AppointmentFilterOptions({
    required this.hasMe,
    required this.dependants,
    required this.doctors,
    required this.clinics,
  });

  factory AppointmentFilterOptions.of(List<Appointment> items) {
    final dependants = <String>{};
    final doctors = <String, String>{};
    final clinics = <String>{};
    var hasMe = false;
    for (final a in items) {
      if (a.dependantName == null) {
        hasMe = true;
      } else {
        dependants.add(a.dependantName!);
      }
      if (a.doctorName != null) {
        doctors.putIfAbsent(a.doctorName!, () => a.clinicLabel);
      }
      clinics.add(a.clinicLabel);
    }
    return AppointmentFilterOptions(
      hasMe: hasMe,
      dependants: dependants.toList(),
      doctors: [
        for (final e in doctors.entries) (name: e.key, clinic: e.value),
      ],
      clinics: clinics.toList(),
    );
  }

  final bool hasMe;
  final List<String> dependants;

  /// Each doctor with the clinic shown under the name.
  final List<({String name, String clinic})> doctors;
  final List<String> clinics;

  @override
  List<Object?> get props => [hasMe, dependants, doctors, clinics];
}
