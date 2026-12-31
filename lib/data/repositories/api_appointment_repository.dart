import 'package:dio/dio.dart';

import '../models/patient.dart';
import '../models/appointment.dart';
import '../models/appointment_filter.dart';
import '../models/booking.dart';
import '../utils/server_text.dart';
import 'appointment_repository.dart';

/// Appointments from the API. The API returns only branchId / doctorId,
/// so clinic and doctor names come from GET /branches/{id} (cached per list call).
class ApiAppointmentRepository implements AppointmentRepository {
  ApiAppointmentRepository(this._dio);

  final Dio _dio;

  final _branches = <int, Future<Map<String, dynamic>?>>{};

  // Loaded data kept in both languages so a language switch re-maps it
  // without a new request.
  final _resolved = <int, Map<String, dynamic>?>{};
  final _rawByList =
      <(AppointmentsTab, AppointmentFilter), List<Map<String, dynamic>>>{};

  String _lang(Response<dynamic> r) =>
      r.requestOptions.headers['X-Locale'] == 'en' ? 'en' : 'ar';

  Future<Map<String, dynamic>?> _branch(int id) =>
      _branches.putIfAbsent(id, () async {
        try {
          final r = await _dio.get<Map<String, dynamic>>('/branches/$id');
          _resolved[id] = r.data;
          return r.data;
        } on DioException {
          _branches.remove(id); // Retry next time.
          return null;
        }
      });

  static Map<String, dynamic> _query(AppointmentFilter f) => {
    'patient': ?f.patient,
    'doctorId': ?f.doctorId,
    'branchId': ?f.branchId,
  };

  @override
  Future<List<Appointment>> list(
    AppointmentsTab tab, {
    AppointmentFilter filter = const AppointmentFilter(),
  }) async {
    _branches.clear();
    final raw = <Map<String, dynamic>>[];
    var lang = 'ar';
    var page = 1;
    var last = 1;

    do {
      final r = await _dio.get<Map<String, dynamic>>(
        '/appointments',
        queryParameters: {'group': tab.name, 'page': page, ..._query(filter)},
      );
      final d = r.data ?? const {};
      lang = _lang(r);
      raw.addAll((d['data'] as List? ?? const []).cast<Map<String, dynamic>>());
      last = d['last_page'] as int? ?? 1;
      page++;
    } while (page <= last && page <= 10);

    final items = await Future.wait(raw.map((a) => _map(a, lang)));
    _rawByList[(tab, filter)] = raw;
    return _sorted(items, tab);
  }

  @override
  List<Appointment>? localized(
    AppointmentsTab tab,
    String lang, {
    AppointmentFilter filter = const AppointmentFilter(),
  }) {
    final raw = _rawByList[(tab, filter)];
    if (raw == null) return null;
    return _sorted([
      for (final a in raw) _build(a, _resolved[a['branchId'] as int], lang),
    ], tab);
  }

  @override
  Future<int> count(AppointmentFilter filter) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/appointments',
      queryParameters: {'page': 1, ..._query(filter)},
    );
    return r.data?['total'] as int? ?? 0;
  }

  @override
  Future<AppointmentChoices> filterChoices() async {
    final r = await _dio.get<Map<String, dynamic>>('/appointments/filters');
    final lang = _lang(r);
    String label(Map<dynamic, dynamic> b) {
      final clinic = serverText(b['clinicName'], lang);
      final branch = serverText(b['name'], lang);
      return branch.isEmpty ? clinic : '$clinic – $branch';
    }

    final branches = [
      for (final b in (r.data?['branches'] as List? ?? const []).cast<Map>())
        (id: b['id'] as int, label: label(b)),
    ];
    final labels = {for (final b in branches) b.id: b.label};
    return AppointmentChoices(
      branches: branches,
      doctors: [
        for (final d in (r.data?['doctors'] as List? ?? const []).cast<Map>())
          (
            id: d['id'] as int,
            name: _doctorName(serverText(d['name'], lang), lang) ?? '',
            branch: labels[d['branchId']] ?? '',
          ),
      ],
    );
  }

  /// Orders a tab's list. The server only says "confirmed" for a past
  /// appointment nobody has marked yet: in "مكتمل" it is simply completed,
  /// with no status and nothing to cancel.
  List<Appointment> _sorted(List<Appointment> items, AppointmentsTab tab) {
    if (tab == AppointmentsTab.completed) {
      for (var i = 0; i < items.length; i++) {
        if (items[i].status == AppointmentStatus.confirmed) {
          items[i] = items[i].withStatus(AppointmentStatus.completed);
        }
      }
    }
    items.sort(
      (a, b) => tab == AppointmentsTab.upcoming
          ? a.dateTime.compareTo(b.dateTime)
          : b.dateTime.compareTo(a.dateTime),
    );
    return items;
  }

  @override
  Future<Appointment> byNumber(int number, {bool emergency = false}) async {
    // Emergency ids are a separate series from appointment ids.
    final r = await _dio.get<Map<String, dynamic>>(
      '/appointments/$number',
      queryParameters: {if (emergency) 'type': 'emergency'},
    );
    return _map(r.data!, _lang(r));
  }

  @override
  Future<void> cancel(int number) async {
    await _dio.post<void>('/appointments/$number/cancel');
  }

  /// POST /appointments. The same [BookingRequest.idempotencyKey] and body
  /// can be sent again after a failure without booking twice.
  @override
  Future<int> book(BookingRequest request) async {
    final at = request.dateTime;
    String two(int n) => n.toString().padLeft(2, '0');
    final r = await _dio.post<Map<String, dynamic>>(
      '/appointments',
      data: {
        'branchId': int.parse(request.clinicId),
        'doctorId': int.parse(request.doctorId),
        'day': '${at.year}-${two(at.month)}-${two(at.day)}',
        'time': '${two(at.hour)}:${two(at.minute)}',
        'specialityId': ?int.tryParse(request.departmentId ?? ''),
        'dependantId': ?int.tryParse(request.dependantId ?? ''),
        'note': ?request.note,
        'offerId': ?int.tryParse(request.offerId ?? ''),
        if (request.reportIds.isNotEmpty)
          'reportIds': [for (final id in request.reportIds) int.parse(id)],
      },
      options: Options(headers: {'Idempotency-Key': request.idempotencyKey}),
    );
    return r.data!['id'] as int;
  }

  /// POST /branches/{id}/emergency: 201 = created, 200 = a request was
  /// already open, with the time of the first request.
  @override
  Future<EmergencyReceipt> bookEmergency({
    required String clinicId,
    String? dependantId,
  }) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/branches/$clinicId/emergency',
      data: {'dependantId': ?int.tryParse(dependantId ?? '')},
    );
    return EmergencyReceipt(
      number: r.data!['id'] as int,
      createdAt:
          DateTime.tryParse('${r.data!['createdAt']}')?.toLocal() ??
          DateTime.now(),
      alreadyRequested: r.statusCode == 200,
    );
  }

  static AppointmentOffer? _offer(Map<dynamic, dynamic>? o, String lang) {
    if (o == null) return null;
    final services = [
      for (final s in o['services'] as List? ?? const [])
        serverText((s as Map)['name'], lang),
    ];
    final speciality = serverText((o['speciality'] as Map?)?['name'], lang);
    return AppointmentOffer(
      title: speciality.isNotEmpty ? speciality : o['text'] as String? ?? '',
      department: _nullIfEmpty(speciality),
      discount: (o['discount'] as num).toDouble(),
      isAmount: o['discountType'] == 'amount',
      services: services,
      from: DateTime.tryParse('${o['from']}'),
      to: DateTime.tryParse('${o['to']}'),
    );
  }

  static String? _nullIfEmpty(String v) => v.isEmpty ? null : v;

  /// Adds the title once: «د.» in Arabic, «Dr.» in English.
  static String? _doctorName(String name, String lang) {
    if (name.isEmpty) return null;
    final hasTitle = RegExp(
      r'^(د\.|Dr\.?)\s',
      caseSensitive: false,
    ).hasMatch(name);
    if (hasTitle) return name;
    return lang == 'en' ? 'Dr. $name' : 'د. $name';
  }

  Future<Appointment> _map(Map<String, dynamic> a, String lang) async =>
      _build(a, await _branch(a['branchId'] as int), lang);

  Appointment _build(
    Map<String, dynamic> a,
    Map<String, dynamic>? branch,
    String lang,
  ) {
    final profile = branch?['profile'] as Map?;
    // The appointment carries its own branch, also when that branch is no
    // longer published ([branch] is then null).
    final own = a['branch'] as Map?;
    final clinic = serverText(
      own?['clinicName'] ?? branch?['clinicName'],
      lang,
    );
    final branchName = serverText(own?['name'] ?? profile?['name'], lang);
    final phone = own?['phone'] ?? profile?['phone'];
    final mapsUrl = own?['mapsUrl'] ?? profile?['mapsUrl'];

    final doctor = (branch?['doctors'] as List? ?? const [])
        .cast<Map>()
        .where((d) => d['id'] == a['doctorId'])
        .firstOrNull;
    // Assumes specialityId matches a department id of the branch.
    final dept = (profile?['departments'] as List? ?? const [])
        .cast<Map>()
        .where((d) => d['id'] == a['specialityId'])
        .firstOrNull;

    final cancellation = a['cancellation'] as Map?;
    final emergency = a['type'] == 'emergency';

    // `patient.holder` (account holder) exists only for a dependant. It may
    // be a bilingual name, `{name: {ar, en}}`, or a plain string.
    final rawHolder = (a['patient'] as Map?)?['holder'];
    final holder = _nullIfEmpty(
      rawHolder is String
          ? rawHolder
          : serverText(
              rawHolder is Map && rawHolder['name'] is Map
                  ? rawHolder['name']
                  : rawHolder,
              lang,
            ),
    );

    final patient = a['patient'] as Map?;
    // `holder` is only sent for a dependant; `isSelf` says it directly.
    final isDependant = patient?['isSelf'] == false || holder != null;

    return Appointment(
      number: a['id'] as int,
      dateTime: DateTime.parse('${a['day']}T${a['time']}:00'),
      clinicLabel: branchName.isEmpty ? clinic : '$clinic – $branchName',
      doctorName: _doctorName(serverText(doctor?['name'], lang), lang),
      specialty: _nullIfEmpty(serverText(dept?['name'], lang)),
      clinicPhone: _nullIfEmpty(phone as String? ?? ''),
      patientName: serverText(a['patient']?['name'], lang),
      holderName: holder,
      dependantName: isDependant
          ? _nullIfEmpty(serverText(patient?['name'], lang))
          : null,
      offer: _offer(a['offer'] as Map?, lang),
      relationship: isDependant
          ? Relationship.values.asNameMap()[patient?['relationship']]
          : null,
      isEmergency: emergency,
      status: switch (a['status']) {
        'attended' => AppointmentStatus.attended,
        'not_attended' => AppointmentStatus.noShow,
        'arrived' => AppointmentStatus.arrived,
        'not_arrived' => AppointmentStatus.notArrived,
        'cancelled' => AppointmentStatus.cancelled,
        _ =>
          emergency
              ? AppointmentStatus
                    .goToClinic // 'new'
              : AppointmentStatus.confirmed,
      },
      cancelledBy: switch (cancellation?['by']) {
        'clinic' => CancelledBy.clinic,
        'patient' => CancelledBy.you,
        'account_deleted' => CancelledBy.accountDeletion,
        _ => null,
      },
      cancelReason: cancellation?['reason'] as String?,
      mapsUrl: _nullIfEmpty(mapsUrl as String? ?? ''),
      history: _nullIfEmpty(a['note'] as String? ?? ''),
      reports: [
        for (final r in (a['reports'] as List? ?? const []).cast<Map>())
          AppointmentReport(id: r['id'] as int, name: r['name'] as String),
      ],
    );
  }
}
