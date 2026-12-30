import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/appointment.dart';
import '../../../data/repositories/appointment_repository.dart';
import 'appointment_filter.dart';

enum AppointmentsStatus { loading, ready, failure }

class AppointmentsState extends Equatable {
  const AppointmentsState({
    this.tab = AppointmentsTab.upcoming,
    this.items = const [],
    this.filter = const AppointmentFilter(),
    this.status = AppointmentsStatus.loading,
    this.offline = false,
  });

  final AppointmentsTab tab;

  /// The tab's list as loaded, before the filter.
  final List<Appointment> items;
  final AppointmentFilter filter;
  final AppointmentsStatus status;

  /// Failure caused by no internet connection (vs. an unknown error).
  final bool offline;

  /// [items] after the filter.
  List<Appointment> get visible => [...items.where(filter.matches)];

  AppointmentFilterOptions get filterOptions =>
      AppointmentFilterOptions.of(items);

  AppointmentsState copyWith({
    AppointmentsTab? tab,
    List<Appointment>? items,
    AppointmentFilter? filter,
    AppointmentsStatus? status,
    bool? offline,
  }) => AppointmentsState(
    tab: tab ?? this.tab,
    items: items ?? this.items,
    filter: filter ?? this.filter,
    status: status ?? this.status,
    offline: offline ?? this.offline,
  );

  @override
  List<Object?> get props => [tab, items, filter, status, offline];
}

/// G1 "مواعيدي" tabs + filter + G2 cancel.
class AppointmentsCubit extends Cubit<AppointmentsState> {
  AppointmentsCubit(
    this._repo, {
    AppointmentsTab tab = AppointmentsTab.upcoming,
  }) : super(AppointmentsState(tab: tab)) {
    selectTab(tab);
  }

  final AppointmentRepository _repo;

  Future<void> selectTab(AppointmentsTab tab) async {
    emit(
      state.copyWith(
        tab: tab,
        items: state.tab == tab ? state.items : const [],
        status: AppointmentsStatus.loading,
        offline: false,
      ),
    );
    try {
      final items = await _repo.list(tab);
      // Ignore a late answer if the tab changed meanwhile.
      if (isClosed || state.tab != tab) return;
      emit(state.copyWith(items: items, status: AppointmentsStatus.ready));
    } catch (e, s) {
      developer.log('Appointments load failed', error: e, stackTrace: s);
      if (!isClosed && state.tab == tab) {
        emit(
          state.copyWith(
            items: const [],
            status: AppointmentsStatus.failure,
            offline: isNetworkError(e),
          ),
        );
      }
    }
  }

  void applyFilter(AppointmentFilter filter) =>
      emit(state.copyWith(filter: filter));

  void clearFilter() => emit(state.copyWith(filter: const AppointmentFilter()));

  /// How many appointments [filter] would leave: "عرض النتائج (n)".
  int countFor(AppointmentFilter filter) =>
      state.items.where(filter.matches).length;

  /// Language switch: shows the list already loaded in [lang], with no
  /// request. The filter holds the old language's texts, so it is cleared.
  /// Nothing happens while the list is still loading.
  void relocalize(String lang) {
    if (state.status != AppointmentsStatus.ready) return;
    final items = _repo.localized(state.tab, lang);
    if (items == null) return;
    emit(state.copyWith(items: items, filter: const AppointmentFilter()));
  }

  /// Returns true when the appointment was cancelled.
  Future<bool> cancel(int number) async {
    try {
      await _repo.cancel(number);
    } catch (e, s) {
      // e.g. 409: it can no longer be cancelled.
      developer.log('Cancel failed', error: e, stackTrace: s);
      return false;
    }
    // Drop it from the list already on screen: no reload, no shimmer.
    if (!isClosed) {
      emit(
        state.copyWith(
          items: [
            for (final a in state.items)
              if (a.number != number) a,
          ],
        ),
      );
    }
    return true;
  }
}
