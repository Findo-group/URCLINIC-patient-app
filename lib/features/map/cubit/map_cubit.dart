import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/map_branch.dart';
import '../../../data/repositories/clinic_repository.dart';

enum MapStatus { loading, ready, failure }

class MapState extends Equatable {
  const MapState({
    this.status = MapStatus.loading,
    this.branches = const [],
    this.selected,
    this.offline = false,
  });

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
  }) => MapState(
    status: status ?? this.status,
    branches: branches ?? this.branches,
    selected: selected != null ? selected() : this.selected,
    offline: offline ?? this.offline,
  );

  @override
  List<Object?> get props => [status, branches, selected, offline];
}

/// C3 map: the published branches (`GET /map`) and the selected pin.
class MapCubit extends Cubit<MapState> {
  MapCubit(this._repo, {required this.lang}) : super(const MapState()) {
    load();
  }

  final ClinicRepository _repo;

  /// Language of the names shown.
  final String lang;

  Future<void> load() async {
    emit(const MapState());
    try {
      final all = await _repo.mapBranches(lang);
      if (isClosed) return;
      emit(
        MapState(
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
      emit(MapState(status: MapStatus.failure, offline: isNetworkError(e)));
    }
  }

  /// Tapping the selected pin again unselects it.
  void select(MapBranch branch) => emit(
    state.copyWith(selected: () => state.selected == branch ? null : branch),
  );

  void clearSelection() => emit(state.copyWith(selected: () => null));
}
