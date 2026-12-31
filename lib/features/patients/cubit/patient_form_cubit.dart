import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../core/utils/arabic_digits.dart';
import '../../../core/utils/phone_validation.dart';
import '../../../data/models/civil_country.dart';
import '../../../data/models/patient.dart';
import '../../../data/repositories/profile_repository.dart';

enum PatientFormStatus {
  loading,
  ready,

  /// The dependant could not be loaded (edit only): full-screen error.
  loadFailed,
  saving,

  /// Saved: the screen goes back to the one that opened it.
  saved,

  /// The save failed: the form stays, with [PatientFormState.failure] or
  /// the [PatientFormState.errors] found before sending.
  saveFailed,
}

/// The fields the form checks before sending.
enum PatientField { firstName, civilId, phone, birthDate, gender, relationship }

/// Why a field failed. The form turns it into localized text.
enum PatientIssue { required, civilId, phoneInvalid, phoneLength }

class PatientFormState extends Equatable {
  const PatientFormState({
    this.dependant,
    this.firstName = '',
    this.secondName = '',
    this.lastName = '',
    this.civilId = '',
    this.civilCountry = CivilCountry.kw,
    this.phone = '',
    this.birthDate,
    this.gender,
    this.relationship,
    this.savedId,
    this.errors = const {},
    this.status = PatientFormStatus.loading,
    this.failure,
    this.offline = false,
  });

  /// Set when editing (H6); null when adding (H5).
  final Dependant? dependant;
  final String firstName;
  final String secondName;
  final String lastName;
  final String civilId;
  final CivilCountry civilCountry;

  /// Local 8 digits; empty = none.
  final String phone;
  final DateTime? birthDate;
  final Gender? gender;
  final Relationship? relationship;

  /// Id of the dependant once [status] is [PatientFormStatus.saved].
  final String? savedId;

  /// Problems found by the checks before the request, per field.
  final Map<PatientField, PatientIssue> errors;
  final PatientFormStatus status;
  final Failure? failure;

  /// [PatientFormStatus.loadFailed] because there is no internet.
  final bool offline;

  /// Also true after saving, while the screen finishes: no second save.
  bool get isSaving =>
      status == PatientFormStatus.saving || status == PatientFormStatus.saved;

  PatientFormState copyWith({
    Dependant? dependant,
    String? firstName,
    String? secondName,
    String? lastName,
    String? civilId,
    CivilCountry? civilCountry,
    String? phone,
    DateTime? birthDate,
    Gender? gender,
    Relationship? relationship,
    String? savedId,
    Map<PatientField, PatientIssue>? errors,
    PatientFormStatus? status,
    Failure? failure,
    bool? offline,
  }) => PatientFormState(
    dependant: dependant ?? this.dependant,
    firstName: firstName ?? this.firstName,
    secondName: secondName ?? this.secondName,
    lastName: lastName ?? this.lastName,
    civilId: civilId ?? this.civilId,
    civilCountry: civilCountry ?? this.civilCountry,
    phone: phone ?? this.phone,
    birthDate: birthDate ?? this.birthDate,
    gender: gender ?? this.gender,
    relationship: relationship ?? this.relationship,
    savedId: savedId ?? this.savedId,
    errors: errors ?? this.errors,
    status: status ?? this.status,
    failure: failure,
    offline: offline ?? this.offline,
  );

  /// The state without [field]'s error (the user is fixing it).
  PatientFormState without(PatientField field) =>
      copyWith(errors: Map.of(errors)..remove(field));

  @override
  List<Object?> get props => [
    dependant,
    firstName,
    secondName,
    lastName,
    civilId,
    civilCountry,
    phone,
    birthDate,
    gender,
    relationship,
    savedId,
    errors,
    status,
    failure,
    offline,
  ];
}

/// H5 add patient / H6 patient data (+ X2-FilesPicker).
///
/// Required: first name, birth date, gender and relationship. Second name,
/// family name, civil ID and phone are optional: they are checked only when
/// filled, and left out of the request when empty (round 3, item 6).
class PatientFormCubit extends Cubit<PatientFormState> {
  PatientFormCubit(this._repo, {this.dependantId})
    : super(const PatientFormState()) {
    load();
  }

  final ProfileRepository _repo;

  /// Null = add (H5); set = edit (H6).
  final String? dependantId;

  Future<void> load() async {
    final id = dependantId;
    if (id == null) {
      emit(state.copyWith(status: PatientFormStatus.ready));
      return;
    }
    emit(state.copyWith(status: PatientFormStatus.loading, offline: false));
    try {
      final d = await _repo.dependant(id);
      final phone = await _ownPhone(d);
      if (isClosed) return;
      emit(
        PatientFormState(
          dependant: d,
          firstName: d.firstName,
          secondName: d.secondName,
          lastName: d.lastName,
          civilId: d.civilId ?? '',
          civilCountry: d.civilCountry ?? CivilCountry.kw,
          phone: phone,
          birthDate: d.birthDate,
          gender: d.gender,
          relationship: d.relationship,
          status: PatientFormStatus.ready,
        ),
      );
    } catch (e, s) {
      developer.log('Dependant load failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PatientFormStatus.loadFailed,
          offline: isNetworkError(e),
        ),
      );
    }
  }

  /// The number to show: empty when it is only the account holder's, which
  /// must not be saved as the dependant's own.
  Future<String> _ownPhone(Dependant d) async {
    final phone = kuwaitLocalPhone(d.phone ?? '');
    final own =
        d.hasOwnPhone ??
        phone != kuwaitLocalPhone((await _repo.profile()).phone);
    return own ? phone : '';
  }

  void setFirstName(String v) =>
      emit(state.copyWith(firstName: v).without(PatientField.firstName));
  void setSecondName(String v) => emit(state.copyWith(secondName: v));
  void setLastName(String v) => emit(state.copyWith(lastName: v));
  void setCivilId(String v) =>
      emit(state.copyWith(civilId: v).without(PatientField.civilId));
  void setCivilCountry(CivilCountry c) =>
      emit(state.copyWith(civilCountry: c).without(PatientField.civilId));
  void setPhone(String v) =>
      emit(state.copyWith(phone: v).without(PatientField.phone));
  void setBirthDate(DateTime d) =>
      emit(state.copyWith(birthDate: d).without(PatientField.birthDate));
  void setGender(Gender g) =>
      emit(state.copyWith(gender: g).without(PatientField.gender));
  void setRelationship(Relationship r) =>
      emit(state.copyWith(relationship: r).without(PatientField.relationship));

  /// What is wrong with the form, per field; empty when it can be sent.
  Map<PatientField, PatientIssue> _validate() {
    final s = state;
    final civilId = s.civilId.trim().westernDigits;
    final phone = s.phone.trim();
    return {
      if (s.firstName.trim().isEmpty)
        PatientField.firstName: PatientIssue.required,
      if (civilId.isNotEmpty &&
          !(civilId.length == s.civilCountry.digits &&
              RegExp(r'^\d+$').hasMatch(civilId)))
        PatientField.civilId: PatientIssue.civilId,
      if (phone.isNotEmpty)
        ...switch (validateKuwaitPhone(phone)) {
          null => const <PatientField, PatientIssue>{},
          PhoneIssue.wrongLength => {
            PatientField.phone: PatientIssue.phoneLength,
          },
          _ => {PatientField.phone: PatientIssue.phoneInvalid},
        },
      if (s.birthDate == null) PatientField.birthDate: PatientIssue.required,
      if (s.gender == null) PatientField.gender: PatientIssue.required,
      if (s.relationship == null)
        PatientField.relationship: PatientIssue.required,
    };
  }

  /// POST /dependants (add) or PUT /dependants/{id} (edit).
  Future<void> save() async {
    if (state.isSaving) return;
    final errors = _validate();
    if (errors.isNotEmpty) {
      emit(
        state.copyWith(errors: errors, status: PatientFormStatus.saveFailed),
      );
      return;
    }

    final s = state;
    emit(s.copyWith(status: PatientFormStatus.saving, errors: const {}));
    String? filled(String v) => v.trim().isEmpty ? null : v.trim();
    final civilId = filled(s.civilId)?.westernDigits;
    final input = DependantInput(
      firstName: s.firstName.trim(),
      secondName: filled(s.secondName),
      lastName: filled(s.lastName),
      civilId: civilId,
      civilCountry: civilId == null ? null : s.civilCountry,
      phone: filled(s.phone)?.westernDigits,
      birthDate: s.birthDate!,
      gender: s.gender!,
      relationship: s.relationship!,
    );
    try {
      final saved = dependantId == null
          ? await _repo.addDependant(input)
          : await _repo.updateDependant(dependantId!, input);
      if (!isClosed) {
        emit(
          state.copyWith(status: PatientFormStatus.saved, savedId: saved.id),
        );
      }
    } catch (e, st) {
      developer.log('Dependant save failed', error: e, stackTrace: st);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: PatientFormStatus.saveFailed,
          failure: e is DioException
              ? Failure.fromDio(e)
              : const Failure(code: 'unknown'),
        ),
      );
    }
  }
}
