import 'package:equatable/equatable.dart';

/// The «مواعيدي» filter, sent to GET /appointments. `null` = "الكل"; the
/// three work together (AND).
class AppointmentFilter extends Equatable {
  const AppointmentFilter({this.patient, this.doctorId, this.branchId});

  /// [patient] value for the account holder ("أنا").
  static const me = 'me';

  /// [me] or a dependant id.
  final String? patient;
  final int? doctorId;
  final int? branchId;

  /// Number shown in "فلتر (n)".
  int get activeCount =>
      (patient == null ? 0 : 1) +
      (doctorId == null ? 0 : 1) +
      (branchId == null ? 0 : 1);

  bool get isActive => activeCount > 0;

  AppointmentFilter withPatient(String? v) =>
      AppointmentFilter(patient: v, doctorId: doctorId, branchId: branchId);
  AppointmentFilter withDoctor(int? v) =>
      AppointmentFilter(patient: patient, doctorId: v, branchId: branchId);
  AppointmentFilter withBranch(int? v) =>
      AppointmentFilter(patient: patient, doctorId: doctorId, branchId: v);

  @override
  List<Object?> get props => [patient, doctorId, branchId];
}

/// One doctor of the patient's appointments, with the branch under the name.
typedef DoctorChoice = ({int id, String name, String branch});

typedef BranchChoice = ({int id, String label});

/// GET /appointments/filters: only the doctors and branches that appear in
/// the patient's appointments. The people come from GET /dependants.
class AppointmentChoices extends Equatable {
  const AppointmentChoices({this.doctors = const [], this.branches = const []});

  final List<DoctorChoice> doctors;
  final List<BranchChoice> branches;

  @override
  List<Object?> get props => [doctors, branches];
}
