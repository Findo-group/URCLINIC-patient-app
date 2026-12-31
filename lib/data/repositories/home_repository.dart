import 'dart:developer' as developer;

import 'package:dio/dio.dart';

import '../models/advert.dart';
import '../models/clinic.dart';
import '../models/home_query.dart';
import '../models/offer.dart';
import '../utils/branch_mapper.dart';
import '../utils/offer_mapper.dart';

/// Everything the home screen shows; [total] counts the clinics of all pages.
typedef HomeRemote = ({
  List<Advert> adverts,
  List<Offer> offers,
  List<Clinic> clinics,
  int total,
});

/// One page of the clinic list.
typedef HomeClinics = ({List<Clinic> clinics, int total});

/// Home screen data: adverts and clinics from GET /branches (filtered, sorted
/// and paged by the server), the offers row from GET /offers.
class HomeRepository {
  HomeRepository(this._dio);

  final Dio _dio;

  // The server sends every text in both languages ({ar, en}). The responses
  // are kept so a language switch re-maps them without a new request.
  List<dynamic>? _branches;
  List<Advert> _adverts = const [];
  List<Map<String, dynamic>> _offers = const [];
  Map<String, dynamic> _offerNames = const {};
  int _total = 0;
  String _lang = 'ar';

  /// The newest list asked for: a late answer to an older one is not kept.
  int _list = 0;

  /// The first page of the list, with the adverts and the offers row.
  Future<HomeRemote> fetchHome([HomeQuery query = const HomeQuery()]) async {
    final request = ++_list;
    final offers = _fetchOffers();
    final r = await _branchesPage(query, 1);
    await offers;
    final data = r.data ?? const <String, dynamic>{};
    final adverts =
        (data['adverts'] as List? ?? const [])
            .map(
              (e) => Advert.fromJson(
                e as Map<String, dynamic>,
                _dio.options.baseUrl,
              ),
            )
            .toList()
          ..sort((a, b) => a.slot.compareTo(b.slot));
    _adverts = adverts;
    if (request == _list) _keep(r, 1);
    return _build(_lang);
  }

  /// A page of the clinic list; page 1 starts a new list.
  Future<HomeClinics> fetchClinics(HomeQuery query, {int page = 1}) async {
    final request = page == 1 ? ++_list : _list;
    final r = await _branchesPage(query, page);
    if (request == _list) _keep(r, page);
    final data = r.data ?? const <String, dynamic>{};
    final branches = data['branches'] as List? ?? const [];
    return (
      clinics: _clinics(branches, _langOf(r)),
      total: data['total'] as int? ?? branches.length,
    );
  }

  /// How many clinics [query] would list.
  Future<int> count(HomeQuery query) async {
    final data = (await _branchesPage(query, 1)).data;
    return data?['total'] as int? ??
        (data?['branches'] as List? ?? const []).length;
  }

  /// The last responses in [lang], with no request. Null before the first load.
  HomeRemote? localized(String lang) => _branches == null ? null : _build(lang);

  Future<Response<Map<String, dynamic>>> _branchesPage(
    HomeQuery query,
    int page,
  ) => _dio.get<Map<String, dynamic>>(
    '/branches',
    queryParameters: {...query.parameters, 'page': page},
  );

  static String _langOf(Response<dynamic> r) =>
      r.requestOptions.headers['X-Locale'] == 'en' ? 'en' : 'ar';

  void _keep(Response<Map<String, dynamic>> r, int page) {
    final data = r.data ?? const <String, dynamic>{};
    final branches = data['branches'] as List? ?? const [];
    _branches = [if (page > 1) ...?_branches, ...branches];
    _total = data['total'] as int? ?? _branches!.length;
    _lang = _langOf(r);
  }

  /// The offers row is not worth failing the home for: it stays as it was.
  Future<void> _fetchOffers() async {
    try {
      final results = await Future.wait([
        _dio.get<Map<String, dynamic>>('/offers', queryParameters: {'page': 1}),
        _dio.get<Map<String, dynamic>>('/offers/filters'),
      ]);
      _offers = (results[0].data?['offers'] as List? ?? const [])
          .cast<Map<String, dynamic>>();
      _offerNames = results[1].data ?? const {};
    } on DioException catch (e, s) {
      developer.log('Home offers failed', error: e, stackTrace: s);
    }
  }

  List<Clinic> _clinics(List<dynamic> branches, String lang) => [
    for (final b in branches)
      BranchMapper.clinic(
        b as Map<String, dynamic>,
        lang,
        baseUrl: _dio.options.baseUrl,
      ),
  ];

  HomeRemote _build(String lang) => (
    adverts: _adverts,
    offers: OfferMapper.list(_offers, _offerNames, lang),
    clinics: _clinics(_branches ?? const [], lang),
    total: _total,
  );
}
