import 'dart:developer' as developer;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/appointment.dart';
import '../../../data/models/booking.dart';
import '../../../data/repositories/appointment_repository.dart';

/// F3 page after booking. It starts from what the booking itself knows (the
/// time is the phone's clock, because POST /emergency sends none), then
/// replaces it with the request read from the server, which has the real time.
/// If that read fails the page keeps what it has.
class EmergencySuccessCubit extends Cubit<Appointment> {
  EmergencySuccessCubit(
    this._repo,
    EmergencyDraft draft,
    EmergencyReceipt receipt,
  ) : super(
        Appointment(
          number: receipt.number,
          dateTime: receipt.createdAt,
          clinicLabel: draft.clinic.label,
          status: AppointmentStatus.goToClinic,
          isEmergency: true,
          patientName: draft.patientName,
          dependantName: draft.dependant?.displayName,
          clinicPhone: draft.clinic.phone,
          mapsUrl: draft.clinic.mapsUrl,
        ),
      ) {
    _load();
  }

  final AppointmentRepository _repo;

  Future<void> _load() async {
    try {
      final saved = await _repo.byNumber(state.number, emergency: true);
      if (!isClosed) emit(saved);
    } catch (e, s) {
      developer.log('Emergency request read failed', error: e, stackTrace: s);
    }
  }
}
