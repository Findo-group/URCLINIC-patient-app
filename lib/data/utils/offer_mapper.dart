import '../models/offer.dart';
import 'branch_mapper.dart';
import 'filters_mapper.dart';

/// Turns the offers of GET /offers into app offers in [lang]. They carry ids
/// only: [filters] is the GET /offers/filters response that names them.
abstract final class OfferMapper {
  static List<Offer> list(
    List<Map<String, dynamic>> offers,
    Map<String, dynamic> filters,
    String lang,
  ) {
    final labels = FiltersMapper.branchLabels(filters, lang);
    final specialities = FiltersMapper.names(filters, 'specialities', lang);
    final services = FiltersMapper.names(filters, 'services', lang);
    return [
      for (final o in offers)
        BranchMapper.offer(
          o,
          branchId: '${o['branchId']}',
          clinicLabel: labels[o['branchId']] ?? '',
          serviceNames: services,
          specialty: specialities[o['specialityId']],
          lang: lang,
        ),
    ];
  }

  /// True when [filters] does not name the branch of some offer.
  static bool misses(
    List<Map<String, dynamic>> offers,
    Map<String, dynamic> filters,
  ) {
    final labels = FiltersMapper.branchLabels(filters, 'ar');
    return offers.any((o) => !labels.containsKey(o['branchId']));
  }
}
