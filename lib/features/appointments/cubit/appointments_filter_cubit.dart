import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/appointment_filter.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../../data/repositories/profile_repository.dart';

enum FilterSheetStatus { loading, ready, failure }

class AppointmentsFilterState extends Equatable {
  const AppointmentsFilterState({
    required this.draft,
    this.status = FilterSheetStatus.loading,
    this.offline = false,
    this.choices = const AppointmentChoices(),
    this.patients = const [],
    this.count,
    this.counting = false,
  });

  /// What is chosen in the sheet, not applied yet.
  final AppointmentFilter draft;
  final FilterSheetStatus status;

  /// [FilterSheetStatus.failure] caused by no internet connection.
  final bool offline;
  final AppointmentChoices choices;

  /// The dependants; "أنا" is added by the view.
  final List<({String id, String name})> patients;

  /// Results [draft] would leave; null while unknown.
  final int? count;
  final bool counting;

  AppointmentsFilterState copyWith({
    AppointmentFilter? draft,
    FilterSheetStatus? status,
    bool? offline,
    AppointmentChoices? choices,
    List<({String id, String name})>? patients,
    int? Function()? count,
    bool? counting,
  }) => AppointmentsFilterState(
    draft: draft ?? this.draft,
    status: status ?? this.status,
    offline: offline ?? this.offline,
    choices: choices ?? this.choices,
    patients: patients ?? this.patients,
    count: count != null ? count() : this.count,
    counting: counting ?? this.counting,
  );

  @override
  List<Object?> get props => [
    draft,
    status,
    offline,
    choices,
    patients,
    count,
    counting,
  ];
}

/// The «مواعيدي» filter sheet: its choices and "عرض النتائج (n)".
class AppointmentsFilterCubit extends Cubit<AppointmentsFilterState> {
  AppointmentsFilterCubit(
    this._appointments,
    this._profile, {
    required AppointmentFilter initial,
  }) : super(AppointmentsFilterState(draft: initial)) {
    load();
  }

  final AppointmentRepository _appointments;
  final ProfileRepository _profile;

  Future<void> load() async {
    emit(AppointmentsFilterState(draft: state.draft));
    try {
      final choicesFuture = _appointments.filterChoices();
      final dependants = await _profile.dependants();
      final choices = await choicesFuture;
      if (isClosed) return;
      emit(
        state.copyWith(
          status: FilterSheetStatus.ready,
          choices: choices,
          patients: [
            for (final d in dependants) (id: d.id, name: d.displayName),
          ],
        ),
      );
      await _count();
    } catch (e, s) {
      developer.log('Filter choices failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: FilterSheetStatus.failure,
          offline: isNetworkError(e),
        ),
      );
    }
  }

  Future<void> pick(AppointmentFilter draft) async {
    if (draft == state.draft) return;
    emit(state.copyWith(draft: draft));
    await _count();
  }

  Future<void> clear() => pick(const AppointmentFilter());

  Future<void> _count() async {
    final draft = state.draft;
    emit(state.copyWith(counting: true, count: () => null));
    int? total;
    try {
      total = await _appointments.count(draft);
    } catch (e, s) {
      // The button then shows no number.
      developer.log('Filter count failed', error: e, stackTrace: s);
    }
    // A late answer for a choice that changed meanwhile.
    if (isClosed || state.draft != draft) return;
    emit(state.copyWith(counting: false, count: () => total));
  }
}
