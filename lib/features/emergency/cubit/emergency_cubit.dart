import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/booking.dart';
import '../../../data/models/clinic.dart';
import '../../../data/models/patient.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../../../data/repositories/profile_repository.dart';

class EmergencyState extends Equatable {
  const EmergencyState({
    this.patientName = '',
    this.dependants = const [],
    this.dependant,
    this.area,
  });

  /// Account holder ("أنا").
  final String patientName;
  final List<Dependant> dependants;

  /// Selected dependant; `null` means "أنا" (F1-Me).
  final Dependant? dependant;

  /// Area name of the branch, when it could be loaded.
  final String? area;

  EmergencyState copyWith({
    String? patientName,
    List<Dependant>? dependants,
    Dependant? Function()? dependant,
    String? area,
  }) => EmergencyState(
    patientName: patientName ?? this.patientName,
    dependants: dependants ?? this.dependants,
    dependant: dependant != null ? dependant() : this.dependant,
    area: area ?? this.area,
  );

  @override
  List<Object?> get props => [patientName, dependants, dependant, area];
}

/// F1 emergency sheet: who the booking is for.
class EmergencyCubit extends Cubit<EmergencyState> {
  EmergencyCubit(
    this._profile,
    this._clinics, {
    required this.clinicId,
    this.lang = 'ar',
  }) : super(const EmergencyState()) {
    _load();
  }

  final ProfileRepository _profile;
  final ClinicRepository _clinics;
  final String clinicId;

  /// Language of the area name shown in the summary.
  final String lang;

  Future<void> _load() async {
    final user = await _profile.profile();
    final dependants = await _profile.dependants();
    final area = await _areaName();
    if (isClosed) return;
    emit(
      EmergencyState(
        patientName: user.displayName,
        dependants: dependants,
        area: area,
      ),
    );
  }

  /// The branch's area for the summary; null if it cannot be loaded (the
  /// booking does not depend on it).
  Future<String?> _areaName() async {
    try {
      return await _clinics.areaName(clinicId, lang);
    } catch (e, s) {
      developer.log('Area name failed', error: e, stackTrace: s);
      return null;
    }
  }

  /// After a patient was added from the form: refreshes the list and selects
  /// the new one (the last in the list).
  Future<void> reloadDependants() async {
    try {
      final dependants = await _profile.dependants();
      if (isClosed || dependants.isEmpty) return;
      emit(
        state.copyWith(
          dependants: dependants,
          dependant: () => dependants.last,
        ),
      );
    } catch (e, s) {
      developer.log('Dependants reload failed', error: e, stackTrace: s);
    }
  }

  void selectMe() => emit(state.copyWith(dependant: () => null));

  void selectDependant(Dependant d) => emit(state.copyWith(dependant: () => d));

  EmergencyDraft draft(Clinic clinic) => EmergencyDraft(
    clinic: clinic,
    patientName: state.patientName,
    dependant: state.dependant,
    area: state.area,
  );
}
