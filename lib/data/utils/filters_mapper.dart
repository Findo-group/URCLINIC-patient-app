import '../models/filter_options.dart';
import 'server_text.dart';

/// Turns a `FilterOptions` object (GET /offers/filters, /search/filters) into
/// sheet choices in [lang].
abstract final class FiltersMapper {
  static FilterOptions options(Map<String, dynamic> json, String lang) {
    // Every branch of one clinic shares its clinicId: one choice per clinic.
    final clinics = <int, String>{
      for (final b in _maps(json['branches']))
        b['clinicId'] as int: serverText(b['clinicName'], lang),
    };
    return FilterOptions(
      clinics: _sorted([
        for (final MapEntry(:key, :value) in clinics.entries)
          FilterChoice(value, [key]),
      ]),
      specialities: _sorted(_named(json['specialities'], lang)),
      services: _sorted(_named(json['services'], lang)),
    );
  }

  /// "Clinic – Branch" by branch id.
  static Map<int, String> branchLabels(
    Map<String, dynamic> json,
    String lang,
  ) => {
    for (final b in _maps(json['branches']))
      b['id'] as int: [
        serverText(b['clinicName'], lang),
        serverText(b['name'], lang),
      ].where((t) => t.isNotEmpty).join(' – '),
  };

  /// Name by server id, for the specialities or services list [key].
  static Map<int, String> names(
    Map<String, dynamic> json,
    String key,
    String lang,
  ) => {
    for (final c in _named(json[key], lang))
      for (final id in c.ids) id: c.name,
  };

  static Iterable<Map<dynamic, dynamic>> _maps(Object? list) =>
      (list as List? ?? const []).cast<Map<dynamic, dynamic>>();

  static List<FilterChoice> _named(Object? list, String lang) => [
    for (final e in _maps(list))
      FilterChoice(serverText(e['name'], lang), [
        for (final id in e['ids'] as List? ?? const []) id as int,
      ]),
  ];

  static List<FilterChoice> _sorted(List<FilterChoice> choices) =>
      choices.where((c) => c.name.isNotEmpty).toList()
        ..sort((a, b) => a.name.compareTo(b.name));
}
