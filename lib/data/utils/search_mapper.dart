import '../models/home_feed.dart';
import 'filters_mapper.dart';
import 'server_text.dart';

/// Turns the results of GET /search into app results in [lang]. [filters] is
/// the GET /search/filters response: it names the ids the results carry.
class SearchMapper {
  SearchMapper(Map<String, dynamic> filters, this.lang, {this.baseUrl = ''})
    : _specialities = FiltersMapper.names(filters, 'specialities', lang),
      _branches = FiltersMapper.branchLabels(filters, lang);

  final String lang;
  final String baseUrl;
  final Map<int, String> _specialities;
  final Map<int, String> _branches;

  /// Null for a type this version does not know.
  SearchResult? result(Map<String, dynamic> r) => switch (r['type']) {
    'doctor' => _doctor(r),
    'clinic' => _clinic(r),
    'speciality' => _group(r, SearchResultType.specialty),
    'service' => _group(r, SearchResultType.service),
    _ => null,
  };

  SearchResult _doctor(Map<String, dynamic> r) {
    final ids = _ints(r['specialityIds']);
    final names = [for (final id in ids) ?_specialities[id]];
    return SearchResult(
      type: SearchResultType.doctor,
      title: serverText(r['name'], lang),
      targetId: '${r['id']}',
      clinicId: '${r['branchId']}',
      clinicLabel: _label(r),
      departmentId: ids.isEmpty ? null : '${ids.first}',
      departmentName: names.isEmpty ? null : names.join(' / '),
      imageUrl: _url(r['photo']),
    );
  }

  SearchResult _clinic(Map<String, dynamic> r) {
    final area = serverText((r['area'] as Map?)?['name'], lang);
    final label = _label(r);
    return SearchResult(
      type: SearchResultType.clinic,
      title: label,
      subtitle: area.isEmpty ? null : area,
      targetId: '${r['id']}',
      clinicId: '${r['id']}',
      clinicLabel: label,
      imageUrl: _url(r['logo']),
    );
  }

  /// A speciality or service: one result for all the branches that have it.
  SearchResult _group(Map<String, dynamic> r, SearchResultType type) {
    final name = serverText(r['name'], lang);
    final ids = _ints(r['ids']);
    final branches = _ints(r['branchIds']);
    final departments = type == SearchResultType.specialty
        ? ids
        : _ints(r['specialityIds']);
    // In one branch it opens that branch's doctors.
    final only = branches.length == 1 ? branches.single : null;
    final department = only == null || departments.isEmpty
        ? null
        : departments.first;
    return SearchResult(
      type: type,
      title: name,
      clinicId: only?.toString(),
      clinicLabel: only == null ? null : _branches[only],
      departmentId: department?.toString(),
      departmentName: type == SearchResultType.specialty
          ? name
          : _specialities[department],
      choice: FilterChoice(name, ids),
      branchCount: branches.length,
    );
  }

  String _label(Map<String, dynamic> r) => [
    serverText(r['clinicName'], lang),
    serverText(r['branchName'], lang),
  ].where((t) => t.isNotEmpty).join(' – ');

  String? _url(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return baseUrl.isEmpty
        ? value
        : Uri.parse(baseUrl).resolve(value).toString();
  }

  static List<int> _ints(Object? list) => [
    for (final v in list as List? ?? const []) v as int,
  ];
}
