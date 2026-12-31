import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/datasources/location_source.dart';
import '../../../data/models/geo_point.dart';
import '../../../data/models/map_branch.dart';
import '../../../data/repositories/clinic_repository.dart';

enum MapStatus { loading, ready, failure }

class MapState extends Equatable {
  const MapState({
    this.status = MapStatus.loading,
    this.branches = const [],
    this.selected,
    this.offline = false,
    this.me,
    this.locating = false,
    this.located = 0,
    this.locationIssue,
    this.locationFailures = 0,
  });

  /// The device's place, once "موقعي" found it.
  final GeoPoint? me;
  final bool locating;

  /// Grows each time the place is found, so the map moves there again.
  final int located;

  /// Why the last search for the place failed.
  final LocationIssue? locationIssue;
  final int locationFailures;

  final MapStatus status;

  /// The branches that have a place on the map.
  final List<MapBranch> branches;

  /// The pin that was tapped (its card is shown), or null.
  final MapBranch? selected;

  /// The load failed for lack of internet (vs. an unknown error).
  final bool offline;

  MapState copyWith({
    MapStatus? status,
    List<MapBranch>? branches,
    MapBranch? Function()? selected,
    bool? offline,
    GeoPoint? me,
    bool? locating,
    int? located,
    LocationIssue? locationIssue,
    int? locationFailures,
  }) => MapState(
    status: status ?? this.status,
    branches: branches ?? this.branches,
    selected: selected != null ? selected() : this.selected,
    offline: offline ?? this.offline,
    me: me ?? this.me,
    locating: locating ?? this.locating,
    located: located ?? this.located,
    locationIssue: locationIssue ?? this.locationIssue,
    locationFailures: locationFailures ?? this.locationFailures,
  );

  @override
  List<Object?> get props => [
    status,
    branches,
    selected,
    offline,
    me,
    locating,
    located,
    locationIssue,
    locationFailures,
  ];
}

/// C3 map: the published branches (`GET /map`) and the selected pin.
class MapCubit extends Cubit<MapState> {
  MapCubit(this._repo, {required this.lang, this._location})
    : super(const MapState()) {
    load();
  }

  final ClinicRepository _repo;

  final LocationSource? _location;

  /// Language of the names shown.
  final String lang;

  /// "موقعي": finds the device and lets the screen move there.
  Future<void> locate() async {
    final location = _location;
    if (location == null || state.locating) return;
    emit(state.copyWith(locating: true));
    try {
      final me = await location.current();
      if (isClosed) return;
      emit(state.copyWith(me: me, locating: false, located: state.located + 1));
    } on LocationException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          locating: false,
          locationIssue: e.issue,
          locationFailures: state.locationFailures + 1,
        ),
      );
    }
  }

  Future<void> load() async {
    emit(state.copyWith(status: MapStatus.loading, offline: false));
    try {
      final all = await _repo.mapBranches(lang);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: MapStatus.ready,
          branches: [
            for (final b in all)
              if (b.hasLocation) b,
          ],
        ),
      );
    } catch (e, s) {
      developer.log('Map load failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(
        state.copyWith(status: MapStatus.failure, offline: isNetworkError(e)),
      );
    }
  }

  /// Tapping the selected pin again unselects it.
  void select(MapBranch branch) => emit(
    state.copyWith(selected: () => state.selected == branch ? null : branch),
  );

  void clearSelection() => emit(state.copyWith(selected: () => null));
}
