import 'package:equatable/equatable.dart';

import 'filter_options.dart';
import 'offer.dart';

/// B6 sort options; the names are the server's `sort` values.
enum OffersSort { highest, lowest, soonest }

/// B5 selection. The server keeps an offer that matches any value of a group,
/// and every group that has a choice.
class OffersFilter extends Equatable {
  const OffersFilter({
    this.clinics = const {},
    this.specialties = const {},
    this.services = const {},
  });

  final Set<FilterChoice> clinics;
  final Set<FilterChoice> specialties;
  final Set<FilterChoice> services;

  int get count => clinics.length + specialties.length + services.length;
  bool get isEmpty => count == 0;

  /// Chips in display order.
  List<FilterChoice> get values => [...clinics, ...specialties, ...services];

  OffersFilter without(FilterChoice v) => OffersFilter(
    clinics: {...clinics}..remove(v),
    specialties: {...specialties}..remove(v),
    services: {...services}..remove(v),
  );

  OffersFilter copyWith({
    Set<FilterChoice>? clinics,
    Set<FilterChoice>? specialties,
    Set<FilterChoice>? services,
  }) => OffersFilter(
    clinics: clinics ?? this.clinics,
    specialties: specialties ?? this.specialties,
    services: services ?? this.services,
  );

  @override
  List<Object?> get props => [clinics, specialties, services];
}

/// One page of offers; [total] counts the matches of every page.
typedef OffersPage = ({List<Offer> items, int total});
