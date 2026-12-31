import 'package:equatable/equatable.dart';

import 'geo_point.dart';

/// B2 sort options. [nearest] needs the device's place.
enum HomeSort { az, za, nearest, discounts }

/// B3 filter selection.
class HomeFilter extends Equatable {
  const HomeFilter({
    this.emergency = false,
    this.discounts = false,
    this.insurerIds = const {},
  });

  final bool emergency;
  final bool discounts;

  /// Selected insurance companies (ids); any selection = "يقبل التأمين".
  /// A branch matches when it accepts at least one of them.
  final Set<int> insurerIds;

  /// Number shown in "فلتر (n)".
  int get activeCount =>
      (emergency ? 1 : 0) + (discounts ? 1 : 0) + (insurerIds.isEmpty ? 0 : 1);

  HomeFilter copyWith({
    bool? emergency,
    bool? discounts,
    Set<int>? insurerIds,
  }) => HomeFilter(
    emergency: emergency ?? this.emergency,
    discounts: discounts ?? this.discounts,
    insurerIds: insurerIds ?? this.insurerIds,
  );

  @override
  List<Object?> get props => [emergency, discounts, insurerIds];
}

/// What the home's clinic list asks GET /branches for.
class HomeQuery extends Equatable {
  const HomeQuery({
    this.filter = const HomeFilter(),
    this.sort = HomeSort.az,
    this.place,
  });

  final HomeFilter filter;
  final HomeSort sort;

  /// Set for [HomeSort.nearest].
  final GeoPoint? place;

  Map<String, dynamic> get parameters => {
    if (filter.emergency) 'emergency': 1,
    if (filter.discounts) 'hasOffers': 1,
    if (filter.insurerIds.isNotEmpty)
      'insuranceId': filter.insurerIds.join(','),
    'sort': switch (sort) {
      HomeSort.az => 'name_asc',
      HomeSort.za => 'name_desc',
      HomeSort.discounts => 'discount',
      HomeSort.nearest => 'nearest',
    },
    if (sort == HomeSort.nearest) ...{
      'lat': ?place?.latitude,
      'lng': ?place?.longitude,
    },
  };

  @override
  List<Object?> get props => [filter, sort, place];
}
