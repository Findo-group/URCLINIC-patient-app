import '../mock/mock_data.dart';
import '../models/appointment.dart';
import '../models/appointment_filter.dart';
import '../models/booking.dart';

abstract interface class AppointmentRepository {
  /// GET /appointments of one tab, narrowed by [filter].
  Future<List<Appointment>> list(
    AppointmentsTab tab, {
    AppointmentFilter filter = const AppointmentFilter(),
  });

  /// The last loaded list of [tab] and [filter] in [lang], with no request.
  /// Null when it was not loaded or the data has only one language (mock).
  List<Appointment>? localized(
    AppointmentsTab tab,
    String lang, {
    AppointmentFilter filter = const AppointmentFilter(),
  });

  /// How many appointments [filter] leaves, over all tabs.
  Future<int> count(AppointmentFilter filter);

  /// GET /appointments/filters.
  Future<AppointmentChoices> filterChoices();
  Future<Appointment> byNumber(int number, {bool emergency = false});
  Future<void> cancel(int number);

  /// Books [request] and returns the new appointment number (E5).
  Future<int> book(BookingRequest request);

  /// Creates (or returns the already open) emergency request at branch
  /// [clinicId], for the account holder or for dependant [dependantId] (F3).
  Future<EmergencyReceipt> bookEmergency({
    required String clinicId,
    String? dependantId,
  });
}

/// In-memory for the session: a cancelled appointment leaves "القادمة"
/// (G1-CancelToast) and shows under "تم الإلغاء" as "ألغيته أنت".
class MockAppointmentRepository implements AppointmentRepository {
  final _upcoming = [...MockData.upcoming];
  final _cancelled = [...MockData.cancelled];

  @override
  List<Appointment>? localized(
    AppointmentsTab tab,
    String lang, {
    AppointmentFilter filter = const AppointmentFilter(),
  }) => null;

  @override
  Future<List<Appointment>> list(
    AppointmentsTab tab, {
    AppointmentFilter filter = const AppointmentFilter(),
  }) async => [
    for (final a in switch (tab) {
      AppointmentsTab.upcoming => _upcoming,
      AppointmentsTab.completed => MockData.completed,
      AppointmentsTab.cancelled => _cancelled,
    })
      if (_matches(a, filter)) a,
  ];

  List<Appointment> get _all => [
    ..._upcoming,
    ...MockData.completed,
    ..._cancelled,
  ];

  // The mock has no ids: a doctor or branch is its place in these lists.
  List<String> get _doctors => {for (final a in _all) ?a.doctorName}.toList();
  List<String> get _branches => {for (final a in _all) a.clinicLabel}.toList();

  bool _matches(Appointment a, AppointmentFilter f) {
    final patient = f.patient;
    final doctor = f.doctorId;
    final branch = f.branchId;
    final dependant = patient == null || patient == AppointmentFilter.me
        ? null
        : MockData.dependants.firstWhere((d) => d.id == patient).firstName;
    return (patient != AppointmentFilter.me || a.dependantName == null) &&
        (dependant == null ||
            (a.dependantName?.startsWith(dependant) ?? false)) &&
        (doctor == null || a.doctorName == _doctors[doctor]) &&
        (branch == null || a.clinicLabel == _branches[branch]);
  }

  @override
  Future<int> count(AppointmentFilter filter) async =>
      _all.where((a) => _matches(a, filter)).length;

  @override
  Future<AppointmentChoices> filterChoices() async => AppointmentChoices(
    doctors: [
      for (final (i, name) in _doctors.indexed)
        (
          id: i,
          name: name,
          branch: _all.firstWhere((a) => a.doctorName == name).clinicLabel,
        ),
    ],
    branches: [
      for (final (i, label) in _branches.indexed) (id: i, label: label),
    ],
  );

  @override
  Future<Appointment> byNumber(int number, {bool emergency = false}) async => [
    ..._upcoming,
    ...MockData.completed,
    ..._cancelled,
  ].firstWhere((a) => a.number == number);

  @override
  Future<void> cancel(int number) async {
    final i = _upcoming.indexWhere((a) => a.number == number);
    if (i < 0) return;
    final a = _upcoming.removeAt(i);
    _cancelled.insert(
      0,
      Appointment(
        number: a.number,
        isEmergency: a.isEmergency,
        dateTime: a.dateTime,
        clinicLabel: a.clinicLabel,
        doctorName: a.doctorName,
        specialty: a.specialty,
        area: a.area,
        patientName: a.patientName,
        dependantName: a.dependantName,
        holderName: a.holderName,
        relationship: a.relationship,
        offer: a.offer,
        status: AppointmentStatus.cancelled,
        cancelledBy: CancelledBy.you,
      ),
    );
  }

  @override
  Future<int> book(BookingRequest request) async => MockData.upcoming[1].number;

  @override
  Future<EmergencyReceipt> bookEmergency({
    required String clinicId,
    String? dependantId,
  }) async => EmergencyReceipt(
    number: MockData.upcoming[0].number,
    createdAt: MockData.upcoming[0].dateTime,
  );
}
