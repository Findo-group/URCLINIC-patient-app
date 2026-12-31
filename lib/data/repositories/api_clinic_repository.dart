import 'package:dio/dio.dart';

import '../models/clinic.dart';
import '../models/doctor.dart';
import '../models/insurance_company.dart';
import '../models/map_branch.dart';
import '../models/home_feed.dart';
import '../models/offer.dart';
import '../models/offers_filter.dart';
import '../utils/branch_mapper.dart';
import '../utils/filters_mapper.dart';
import '../utils/search_mapper.dart';
import '../utils/server_text.dart';
import 'clinic_repository.dart';

/// Branch data from GET /branches/{id}: the clinic page, its offers and its
/// doctors all come from that one response. The offers list and the search are
/// filtered by the server (GET /offers, GET /search).
class ApiClinicRepository extends MockClinicRepository {
  ApiClinicRepository(this._dio);

  final Dio _dio;

  // The raw branch is kept so a language switch re-maps it with no request,
  // and so every screen of one clinic shares a single request.
  final _raw = <String, Map<String, dynamic>>{};
  final _lang = <String, String>{};

  /// Server ids are numbers; the mock flows (booking demo) still use ids
  /// like `c1`, which stay on the mock.
  static bool _isServerId(String id) => int.tryParse(id) != null;

  Future<Map<String, dynamic>> _branch(
    String id, {
    bool refresh = false,
  }) async {
    if (refresh || !_raw.containsKey(id)) {
      final r = await _dio.get<Map<String, dynamic>>('/branches/$id');
      _raw[id] = r.data ?? const {};
      _lang[id] = r.requestOptions.headers['X-Locale'] == 'en' ? 'en' : 'ar';
    }
    return _raw[id]!;
  }

  String get _base => _dio.options.baseUrl;

  // GET /areas as sent (governorates with their areas, both languages).
  List<Map<String, dynamic>>? _areas;

  Future<List<Map<String, dynamic>>> _loadAreas() async =>
      _areas ??= ((await _dio.get<List<dynamic>>('/areas')).data ?? const [])
          .cast<Map<String, dynamic>>();

  /// Area id -> name in [lang], from the areas already loaded (empty before).
  Map<int, String> _areaNames(String lang) => {
    for (final governorate in _areas ?? const <Map<String, dynamic>>[])
      for (final area
          in (governorate['areas'] as List? ?? const []).cast<Map>())
        if (area['id'] is int && serverText(area['name'], lang).isNotEmpty)
          area['id'] as int: serverText(area['name'], lang),
  };

  /// GET /map: every published branch with its place. The names come in both
  /// languages; the area name is added when the areas could be loaded.
  @override
  Future<List<MapBranch>> mapBranches(String lang) async {
    final r = await _dio.get<List<dynamic>>('/map');
    try {
      await _loadAreas();
    } on DioException {
      // Only the area line of the card is lost.
    }
    final areas = _areaNames(lang);
    return [
      for (final m in (r.data ?? const []).cast<Map<String, dynamic>>())
        _mapBranch(m, lang, areas),
    ];
  }

  static MapBranch _mapBranch(
    Map<String, dynamic> m,
    String lang,
    Map<int, String> areas,
  ) {
    final clinic = serverText(m['clinicName'], lang);
    final branch = serverText(m['branchName'], lang);
    final coordinates = m['coordinates'] as Map<String, dynamic>?;
    final url = m['mapsUrl'] as String? ?? '';
    return MapBranch(
      id: '${m['id']}',
      label: branch.isEmpty ? clinic : '$clinic – $branch',
      area: areas[m['areaId']],
      mapsUrl: url.isEmpty ? null : url,
      latitude: (coordinates?['latitude'] as num?)?.toDouble(),
      longitude: (coordinates?['longitude'] as num?)?.toDouble(),
    );
  }

  @override
  Future<String?> areaName(String clinicId, String lang) async {
    if (!_isServerId(clinicId)) return super.areaName(clinicId, lang);
    final area = (await _branch(clinicId))['area'] as Map?;
    final name = serverText(area?['name'], lang);
    return name.isEmpty ? null : name;
  }

  // GET /insurance-companies as sent (both languages), so a language switch
  // re-maps the names with no request.
  List<Map<String, dynamic>>? _insurers;

  // The language the names were last shown in, so a screen opened after a
  // language switch reuses the list without asking the server again.
  String _insurersLang = 'ar';

  @override
  Future<List<InsuranceCompany>> insuranceCompanies({
    bool refresh = true,
  }) async {
    if (refresh || _insurers == null) {
      final r = await _dio.get<List<dynamic>>('/insurance-companies');
      _insurers = (r.data ?? const []).cast<Map<String, dynamic>>();
      _insurersLang = r.requestOptions.headers['X-Locale'] == 'en'
          ? 'en'
          : 'ar';
    }
    return _insurerNames(_insurersLang);
  }

  @override
  List<InsuranceCompany>? localizedInsuranceCompanies(String lang) {
    if (_insurers == null) return null;
    _insurersLang = lang;
    return _insurerNames(lang);
  }

  List<InsuranceCompany> _insurerNames(String lang) => [
    for (final c in _insurers ?? const <Map<String, dynamic>>[])
      InsuranceCompany(
        id: c['id'] as int,
        name: serverText(c['name'], lang),
        logoUrl: (c['logo'] as String?)?.isNotEmpty == true
            ? c['logo'] as String
            : null,
      ),
  ];

  // -------------------------------------------------------------- offers
  // GET /offers sends ids only; the names come with GET /offers/filters.
  Map<String, dynamic>? _offerFilters;
  String _offerLang = 'ar';

  Future<Map<String, dynamic>> _loadOfferFilters() async {
    final r = await _dio.get<Map<String, dynamic>>('/offers/filters');
    _offerLang = r.requestOptions.headers['X-Locale'] == 'en' ? 'en' : 'ar';
    return _offerFilters = r.data ?? const {};
  }

  @override
  Future<FilterOptions> offerFilterOptions() async {
    final json = await _loadOfferFilters();
    return FiltersMapper.options(json, _offerLang);
  }

  @override
  Future<OffersPage> offers({
    OffersFilter filter = const OffersFilter(),
    OffersSort sort = OffersSort.soonest,
    int page = 1,
  }) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/offers',
      queryParameters: {
        'clinicId': ?choiceIds(filter.clinics),
        'specialityId': ?choiceIds(filter.specialties),
        'serviceId': ?choiceIds(filter.services),
        'sort': sort.name,
        'page': page,
      },
    );
    final data = r.data ?? const <String, dynamic>{};
    final raw = (data['offers'] as List? ?? const [])
        .cast<Map<String, dynamic>>();
    var names = _offerFilters ?? await _loadOfferFilters();
    var labels = FiltersMapper.branchLabels(names, _offerLang);
    // A branch published its first offer after the names were read.
    if (raw.any((o) => !labels.containsKey(o['branchId']))) {
      names = await _loadOfferFilters();
      labels = FiltersMapper.branchLabels(names, _offerLang);
    }
    final specialities = FiltersMapper.names(names, 'specialities', _offerLang);
    final services = FiltersMapper.names(names, 'services', _offerLang);
    return (
      items: [
        for (final o in raw)
          BranchMapper.offer(
            o,
            branchId: '${o['branchId']}',
            clinicLabel: labels[o['branchId']] ?? '',
            serviceNames: services,
            specialty: specialities[o['specialityId']],
            lang: _offerLang,
          ),
      ],
      total: data['total'] as int? ?? raw.length,
    );
  }

  @override
  Future<FilterChoice> clinicChoice(String branchId) async {
    if (!_isServerId(branchId)) return super.clinicChoice(branchId);
    final branch = await _branch(branchId);
    return FilterChoice(serverText(branch['clinicName'], _lang[branchId]!), [
      branch['clinicId'] as int,
    ]);
  }

  // -------------------------------------------------------------- search
  // The results carry ids; GET /search/filters names them.
  Map<String, dynamic>? _searchFilters;
  String _searchLang = 'ar';

  Future<Map<String, dynamic>> _loadSearchFilters() async {
    final r = await _dio.get<Map<String, dynamic>>('/search/filters');
    _searchLang = r.requestOptions.headers['X-Locale'] == 'en' ? 'en' : 'ar';
    return _searchFilters = r.data ?? const {};
  }

  @override
  Future<SearchFilterOptions> searchFilterOptions() async {
    final json = await _loadSearchFilters();
    final options = FiltersMapper.options(json, _searchLang);
    var insurers = const <InsuranceCompany>[];
    try {
      insurers = await insuranceCompanies(refresh: false);
    } on DioException {
      // Only the insurance filter is lost; the search still works.
    }
    return SearchFilterOptions(
      specialties: options.specialities,
      clinics: options.clinics,
      services: options.services,
      insurers: [
        for (final c in insurers) FilterChoice(c.name, [c.id]),
      ],
    );
  }

  /// The server's limit of `q`.
  static const _maxQuery = 120;

  @override
  Future<SearchPage> search(
    String query,
    SearchFilter filter, {
    SearchResultType? type,
    int page = 1,
  }) async {
    final q = query.trim();
    final insurers = choiceIds(filter.insurers);
    final r = await _dio.get<Map<String, dynamic>>(
      '/search',
      queryParameters: {
        if (q.isNotEmpty)
          'q': q.length > _maxQuery ? q.substring(0, _maxQuery) : q,
        'specialityId': ?choiceIds(filter.specialties),
        'clinicId': ?choiceIds(filter.clinics),
        'serviceId': ?choiceIds(filter.services),
        'insuranceId': ?insurers,
        if (insurers == null && filter.anyInsurance) 'hasInsurance': 1,
        'gender': ?filter.gender?.name,
        if (filter.emergency) 'emergency': 1,
        if (filter.discounts) 'hasOffers': 1,
        'type': ?switch (type) {
          null => null,
          SearchResultType.specialty => 'speciality',
          _ => type.name,
        },
        'page': page,
      },
    );
    final data = r.data ?? const <String, dynamic>{};
    final mapper = SearchMapper(
      _searchFilters ?? await _loadSearchFilters(),
      _searchLang,
      baseUrl: _base,
    );
    final raw = (data['results'] as List? ?? const [])
        .cast<Map<String, dynamic>>();
    return (
      items: [for (final e in raw) ?mapper.result(e)],
      total: data['total'] as int? ?? raw.length,
    );
  }

  @override
  Future<Clinic> clinic(String id, {bool refresh = true}) async {
    if (!_isServerId(id)) return super.clinic(id);
    final branch = await _branch(id, refresh: refresh);
    return BranchMapper.clinic(branch, _lang[id]!, baseUrl: _base);
  }

  @override
  Future<(List<Offer>, int)> branchOffers(String clinicId) async {
    if (!_isServerId(clinicId)) return super.branchOffers(clinicId);
    final offers = BranchMapper.offers(
      await _branch(clinicId),
      _lang[clinicId]!,
    );
    return (offers, offers.length);
  }

  @override
  Future<List<Doctor>> doctors({
    required String clinicId,
    String? departmentId,
  }) async {
    if (!_isServerId(clinicId)) {
      return super.doctors(clinicId: clinicId, departmentId: departmentId);
    }
    final branch = await _branch(clinicId);
    return BranchMapper.doctors(
      branch,
      _lang[clinicId]!,
      baseUrl: _base,
      departmentId: departmentId,
    );
  }

  @override
  Future<Doctor> doctor({required String clinicId, required String id}) async {
    if (!_isServerId(clinicId)) return super.doctor(clinicId: clinicId, id: id);
    final branch = await _branch(clinicId);
    return BranchMapper.doctors(
      branch,
      _lang[clinicId]!,
      baseUrl: _base,
    ).firstWhere((d) => d.id == id);
  }

  @override
  Future<List<TimeSlot>> slots({
    required String clinicId,
    required String doctorId,
    required DateTime day,
  }) async {
    if (!_isServerId(clinicId)) {
      return super.slots(clinicId: clinicId, doctorId: doctorId, day: day);
    }
    final r = await _dio.get<Map<String, dynamic>>(
      '/branches/$clinicId/doctors/$doctorId/times',
      queryParameters: {'day': _isoDate(day)},
    );
    final slots = <TimeSlot>[];
    for (final t in r.data?['times'] as List? ?? const []) {
      final parts = '${t['time']}'.split(':');
      slots.add(
        TimeSlot(
          DateTime(
            day.year,
            day.month,
            day.day,
            int.parse(parts[0]),
            int.parse(parts[1]),
          ),
          booked: t['available'] != true,
        ),
      );
    }
    return slots..sort((a, b) => a.time.compareTo(b.time));
  }

  static String _isoDate(DateTime d) =>
      DateTime(d.year, d.month, d.day).toIso8601String().substring(0, 10);

  @override
  (Clinic, List<Offer>)? localizedBranch(String id, String lang) {
    final branch = _raw[id];
    if (branch == null) return null;
    return (
      BranchMapper.clinic(branch, lang, baseUrl: _base),
      BranchMapper.offers(branch, lang),
    );
  }

  @override
  List<Doctor>? localizedDoctors({
    required String clinicId,
    required String lang,
    String? departmentId,
  }) {
    final branch = _raw[clinicId];
    if (branch == null) return null;
    return BranchMapper.doctors(
      branch,
      lang,
      baseUrl: _base,
      departmentId: departmentId,
    );
  }

  @override
  Doctor? localizedDoctor({
    required String clinicId,
    required String id,
    required String lang,
  }) => localizedDoctors(
    clinicId: clinicId,
    lang: lang,
  )?.where((d) => d.id == id).firstOrNull;
}
