import '../mock/mock_data.dart';
import '../models/clinic.dart';
import '../models/doctor.dart';
import '../models/filter_options.dart';
import '../models/home_feed.dart';
import '../models/insurance_company.dart';
import '../models/map_branch.dart';
import '../models/offer.dart';
import '../models/offers_filter.dart';

/// Clinics, offers, doctors, slots and search.
abstract interface class ClinicRepository {
  Future<HomeFeed> homeFeed();

  /// The choices of the offers filter (GET /offers/filters).
  Future<FilterOptions> offerFilterOptions();

  /// GET /offers: filtered, sorted and paged by the server.
  Future<OffersPage> offers({
    OffersFilter filter = const OffersFilter(),
    OffersSort sort = OffersSort.soonest,
    int page = 1,
  });

  /// The clinic of branch [branchId], as an offers filter choice.
  Future<FilterChoice> clinicChoice(String branchId);

  /// Every insurance company (GET /insurance-companies). A branch lists the
  /// ones it accepts by id in `Clinic.insuranceIds`. [refresh] false reuses
  /// the list already loaded, if any.
  Future<List<InsuranceCompany>> insuranceCompanies({bool refresh = true});

  /// The companies already loaded, shown in [lang] with no request. Null when
  /// nothing was loaded (always null for the mock).
  List<InsuranceCompany>? localizedInsuranceCompanies(String lang);

  /// Offers shown on the clinic page (D1) and the total count.
  Future<(List<Offer>, int)> branchOffers(String clinicId);

  /// [refresh] false reuses the branch already loaded for [id], if any.
  Future<Clinic> clinic(String id, {bool refresh = true});

  /// The clinic and offers already loaded for [id], shown in [lang] with no
  /// request. Null when nothing was loaded (always null for the mock).
  (Clinic, List<Offer>)? localizedBranch(String id, String lang);

  /// Name of the area of branch [clinicId] in [lang], or null
  /// when it is unknown.
  Future<String?> areaName(String clinicId, String lang);

  /// The published branches for the map (GET /map), names in [lang].
  Future<List<MapBranch>> mapBranches(String lang);
  Future<List<Doctor>> doctors({
    required String clinicId,
    String? departmentId,
  });
  Future<Doctor> doctor({required String clinicId, required String id});

  /// The doctors / doctor already loaded, shown in [lang] with no request.
  /// Null when nothing was loaded (always null for the mock).
  List<Doctor>? localizedDoctors({
    required String clinicId,
    required String lang,
    String? departmentId,
  });
  Doctor? localizedDoctor({
    required String clinicId,
    required String id,
    required String lang,
  });

  /// Times of [doctorId] on [day] (GET /times); booked ones are `booked`.
  Future<List<TimeSlot>> slots({
    required String clinicId,
    required String doctorId,
    required DateTime day,
  });

  /// C1 results for [query] and [filter].
  Future<List<SearchResult>> search(String query, SearchFilter filter);

  /// "عرض النتائج (n)" in the C2 filter: the results [query] and [filter]
  /// would give. Call it after [search] / [searchFilterOptions] loaded.
  int searchCount(String query, SearchFilter filter);

  Future<SearchFilterOptions> searchFilterOptions();
}

class MockClinicRepository implements ClinicRepository {
  @override
  Future<String?> areaName(String clinicId, String lang) async =>
      (await clinic(clinicId, refresh: false)).area;

  @override
  Future<HomeFeed> homeFeed() async => MockData.homeFeed;

  static String _clinicName(Offer o) => o.clinicLabel.split(' – ').first;

  @override
  Future<FilterOptions> offerFilterOptions() async {
    List<FilterChoice> choices(Iterable<String> names) => [
      for (final n in names.toSet().toList()..sort()) FilterChoice(n),
    ];
    return FilterOptions(
      clinics: choices(MockData.allOffers.map(_clinicName)),
      specialities: choices(MockData.offerSpecialties),
      services: choices([
        for (final o in MockData.allOffers) ...o.filterServices,
      ]),
    );
  }

  @override
  Future<OffersPage> offers({
    OffersFilter filter = const OffersFilter(),
    OffersSort sort = OffersSort.soonest,
    int page = 1,
  }) async {
    bool has(Set<FilterChoice> group, Iterable<String> values) =>
        group.isEmpty || group.any((c) => values.contains(c.name));
    final items = [
      for (final o in MockData.allOffers)
        if (has(filter.clinics, [_clinicName(o)]) &&
            has(filter.specialties, [?o.specialty]) &&
            has(filter.services, o.filterServices))
          o,
    ];
    return (items: items, total: items.length);
  }

  @override
  Future<FilterChoice> clinicChoice(String branchId) async =>
      FilterChoice((await clinic(branchId)).name);

  @override
  Future<List<InsuranceCompany>> insuranceCompanies({
    bool refresh = true,
  }) async => MockData.insuranceCompanies;

  @override
  List<InsuranceCompany>? localizedInsuranceCompanies(String lang) => null;

  @override
  Future<(List<Offer>, int)> branchOffers(String clinicId) async =>
      (MockData.branchOffers, MockData.branchOffersTotal);

  /// The demo opens the same clinic page from every card.
  @override
  Future<Clinic> clinic(String id, {bool refresh = true}) async =>
      MockData.clinic1;

  @override
  (Clinic, List<Offer>)? localizedBranch(String id, String lang) => null;

  @override
  Future<List<MapBranch>> mapBranches(String lang) async =>
      MockData.mapBranches;

  @override
  Future<List<Doctor>> doctors({
    required String clinicId,
    String? departmentId,
  }) async => MockData.doctors;

  @override
  List<Doctor>? localizedDoctors({
    required String clinicId,
    required String lang,
    String? departmentId,
  }) => null;

  @override
  Doctor? localizedDoctor({
    required String clinicId,
    required String id,
    required String lang,
  }) => null;

  /// The demo opens the same doctor page from every card.
  @override
  Future<Doctor> doctor({required String clinicId, required String id}) async =>
      MockData.doctor1;

  /// The demo's times moved onto the requested [day].
  @override
  Future<List<TimeSlot>> slots({
    required String clinicId,
    required String doctorId,
    required DateTime day,
  }) async => [
    for (final s in [...MockData.morningSlots, ...MockData.eveningSlots])
      TimeSlot(
        DateTime(day.year, day.month, day.day, s.time.hour, s.time.minute),
        booked: s.booked,
      ),
  ];

  // Mock: any filter gives the demo's filtered list (C1-Chips);
  // otherwise any typed text gives the demo's results (C1-AllTypes).
  @override
  Future<List<SearchResult>> search(String query, SearchFilter filter) async {
    if (!filter.isEmpty) return MockData.filteredSearchResults;
    return query.trim().isEmpty ? const [] : MockData.searchResults;
  }

  @override
  int searchCount(String query, SearchFilter filter) => filter.isEmpty
      ? MockData.searchResults.length
      : MockData.filteredSearchResults.length;

  @override
  Future<SearchFilterOptions> searchFilterOptions() async =>
      MockData.searchFilterOptions;
}
