import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/appointment.dart';
import '../../../data/repositories/appointment_repository.dart';

enum AppointmentDetailsStatus { loading, ready, failure }

class AppointmentDetailsState extends Equatable {
  const AppointmentDetailsState({
    this.status = AppointmentDetailsStatus.loading,
    this.appointment,
    this.offline = false,
  });

  final AppointmentDetailsStatus status;
  final Appointment? appointment;

  /// The load failed for lack of internet (vs. an unknown error).
  final bool offline;

  @override
  List<Object?> get props => [status, appointment, offline];
}

/// G3 "تفاصيل الموعد": one appointment by its number.
class AppointmentDetailsCubit extends Cubit<AppointmentDetailsState> {
  AppointmentDetailsCubit(this._repo, this.number, {this.emergency = false})
    : super(const AppointmentDetailsState()) {
    load();
  }

  final AppointmentRepository _repo;
  final int number;

  /// Emergency ids are their own series (`type=emergency`).
  final bool emergency;

  Future<void> load() async {
    emit(const AppointmentDetailsState());
    try {
      final appointment = await _repo.byNumber(number, emergency: emergency);
      if (isClosed) return;
      emit(
        AppointmentDetailsState(
          status: AppointmentDetailsStatus.ready,
          appointment: appointment,
        ),
      );
    } catch (e, s) {
      developer.log('Appointment load failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(
        AppointmentDetailsState(
          status: AppointmentDetailsStatus.failure,
          offline: isNetworkError(e),
        ),
      );
    }
  }
}
