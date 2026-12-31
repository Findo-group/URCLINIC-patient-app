import 'package:dio/dio.dart';

import '../models/advert.dart';
import '../models/clinic.dart';
import '../models/geo_point.dart';
import '../models/offer.dart';
import '../utils/branch_mapper.dart';

/// Everything the home screen shows, from a single GET /branches.
typedef HomeRemote = ({
  List<Advert> adverts,
  List<Offer> offers,
  List<Clinic> clinics,
});

/// Home screen data from GET /branches: adverts, offers and clinics.
class HomeRepository {
  HomeRepository(this._dio);

  final Dio _dio;

  // The server sends every text in both languages ({ar, en}). The response is
  // kept so a language switch re-maps it without a new request.
  Map<String, dynamic>? _data;
  List<Advert> _adverts = const [];

  Future<HomeRemote> fetchHome() async {
    // Assumes the Dio baseUrl already ends with /v1. Every page is loaded so
    // the home filters see all the branches, not only the first page.
    final first = await _page(1);
    final data = {...first.data};
    final branches = [...first.branches];
    final total = first.data['total'] as int? ?? branches.length;
    for (var page = 2; page <= _maxPages && branches.length < total; page++) {
      final next = await _page(page);
      if (next.branches.isEmpty) break;
      branches.addAll(next.branches);
    }
    data['branches'] = branches;
    final lang = first.lang;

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

    _data = data;
    _adverts = adverts;
    return _build(lang);
  }

  /// Branch ids from the nearest to [from] (branches without a place last).
  Future<List<String>> nearestOrder(GeoPoint from) async {
    final ids = <String>[];
    for (var page = 1; page <= _maxPages; page++) {
      final r = await _dio.get<Map<String, dynamic>>(
        '/branches',
        queryParameters: {
          'sort': 'nearest',
          'lat': from.latitude,
          'lng': from.longitude,
          'page': page,
        },
      );
      final data = r.data ?? const <String, dynamic>{};
      final branches = data['branches'] as List? ?? const [];
      ids.addAll([for (final b in branches) '${(b as Map)['id']}']);
      final total = data['total'] as int? ?? ids.length;
      if (branches.isEmpty || ids.length >= total) break;
    }
    return ids;
  }

  /// Safety stop so a wrong `total` can never loop forever.
  static const _maxPages = 50;

  Future<({Map<String, dynamic> data, List<dynamic> branches, String lang})>
  _page(int page) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/branches',
      queryParameters: {'page': page},
    );
    final data = r.data ?? const <String, dynamic>{};
    return (
      data: data,
      branches: data['branches'] as List? ?? const [],
      lang: r.requestOptions.headers['X-Locale'] == 'en' ? 'en' : 'ar',
    );
  }

  /// The last response in [lang], with no request. Null before the first load.
  HomeRemote? localized(String lang) => _data == null ? null : _build(lang);

  HomeRemote _build(String lang) {
    final data = _data ?? const <String, dynamic>{};
    final adverts = _adverts;

    final clinics = <Clinic>[];
    final offers = <Offer>[];

    for (final branch in data['branches'] as List? ?? const []) {
      final map = branch as Map<String, dynamic>;
      offers.addAll(BranchMapper.offers(map, lang));
      clinics.add(
        BranchMapper.clinic(map, lang, baseUrl: _dio.options.baseUrl),
      );
    }

    return (adverts: adverts, offers: offers, clinics: clinics);
  }
}
