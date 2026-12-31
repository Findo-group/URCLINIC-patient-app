import 'dart:async';
import 'dart:developer' as developer;

import 'package:dio/dio.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/appointment.dart';
import '../../../data/models/appointment_filter.dart';
import '../../../data/repositories/appointment_repository.dart';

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

  /// The tab's list, as the server filtered it.
  final List<Appointment> items;
  final AppointmentFilter filter;
  final AppointmentsStatus status;

  /// Failure caused by no internet connection (vs. an unknown error).
  final bool offline;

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

  // Only the newest load may answer.
  var _request = 0;

  Future<void> selectTab(AppointmentsTab tab) async {
    final request = ++_request;
    emit(
      state.copyWith(
        tab: tab,
        items: state.tab == tab ? state.items : const [],
        status: AppointmentsStatus.loading,
        offline: false,
      ),
    );
    try {
      final items = await _repo.list(tab, filter: state.filter);
      // Ignore a late answer if the tab or filter changed meanwhile.
      if (isClosed || request != _request) return;
      emit(state.copyWith(items: items, status: AppointmentsStatus.ready));
    } catch (e, s) {
      developer.log('Appointments load failed', error: e, stackTrace: s);
      if (!isClosed && request == _request) {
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

  Future<void> applyFilter(AppointmentFilter filter) {
    if (filter == state.filter) return Future.value();
    emit(state.copyWith(filter: filter, items: const []));
    return selectTab(state.tab);
  }

  Future<void> clearFilter() => applyFilter(const AppointmentFilter());

  /// Language switch: shows the list already loaded in [lang], with no
  /// request. Nothing happens while the list is still loading.
  void relocalize(String lang) {
    if (state.status != AppointmentsStatus.ready) return;
    final items = _repo.localized(state.tab, lang, filter: state.filter);
    if (items == null) return;
    emit(state.copyWith(items: items));
  }

  /// Cancels appointment [number]; returns why it could not, or null.
  Future<Failure?> cancel(int number) async {
    try {
      await _repo.cancel(number);
    } catch (e, s) {
      developer.log('Cancel failed', error: e, stackTrace: s);
      final failure = e is DioException
          ? Failure.fromDio(e)
          : const Failure(code: 'unknown');
      // Its time has come: the list on screen is out of date.
      if (failure.code == 'already_started' && !isClosed) {
        unawaited(selectTab(state.tab));
      }
      return failure;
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
    return null;
  }
}
