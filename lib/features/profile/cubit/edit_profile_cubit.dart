import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../core/utils/phone_validation.dart';
import '../../../data/models/civil_country.dart';
import '../../../data/models/patient.dart';
import '../../../data/models/verification_challenge.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../auth/cubit/signup_validator.dart';
import 'profile_cubits.dart';

/// The longest address the server takes (`PUT /me`).
const maxAddressLength = 500;

/// What the edit form holds when "تحديث" is pressed.
class EditProfileInput extends Equatable {
  const EditProfileInput({
    required this.firstName,
    required this.secondName,
    required this.lastName,
    required this.civilId,
    required this.civilCountry,
    required this.email,
    required this.phone,
    required this.address,
    required this.gender,
    required this.birthDate,
  });

  final String firstName;
  final String secondName;
  final String lastName;
  final String civilId;
  final CivilCountry civilCountry;
  final String email;

  /// The 8 local digits, in western digits.
  final String phone;
  final String address;
  final Gender gender;
  final DateTime birthDate;

  @override
  List<Object?> get props => [
    firstName,
    secondName,
    lastName,
    civilId,
    civilCountry,
    email,
    phone,
    address,
    gender,
    birthDate,
  ];
}

enum ContactKind { phone, email }

/// A new phone or email waiting for its code (the code dialog).
class ContactChange extends Equatable {
  const ContactChange({
    required this.kind,
    required this.value,
    required this.challenge,
  });

  final ContactKind kind;
  final String value;
  final VerificationChallenge challenge;

  @override
  List<Object?> get props => [kind, value, challenge.challenge];
}

class EditProfileState extends Equatable {
  const EditProfileState({
    this.errors = const {},
    this.attempt = 0,
    this.saving = false,
    this.pending,
    this.done = false,
    this.failure,
  });

  /// Field → why it is invalid (local checks and server answers).
  final Map<SignupField, SignupIssue> errors;

  /// Grows on every press of "تحديث" that fails, so the view scrolls to the
  /// first error even when the errors are the same as before.
  final int attempt;
  final bool saving;

  /// Set while the code dialog must be on screen.
  final ContactChange? pending;

  /// Everything was saved and confirmed: the screen closes.
  final bool done;

  /// A failure with no field to show it on (shown as a toast).
  final Failure? failure;

  EditProfileState copyWith({
    Map<SignupField, SignupIssue>? errors,
    int? attempt,
    bool? saving,
    ContactChange? pending,
    bool clearPending = false,
    bool? done,
    Failure? failure,
    bool clearFailure = false,
  }) => EditProfileState(
    errors: errors ?? this.errors,
    attempt: attempt ?? this.attempt,
    saving: saving ?? this.saving,
    pending: clearPending ? null : pending ?? this.pending,
    done: done ?? this.done,
    failure: clearFailure ? null : failure ?? this.failure,
  );

  @override
  List<Object?> get props => [errors, attempt, saving, pending, done, failure];
}

/// Edit profile (page 17). Name, gender, birth date, civil ID and address are
/// saved with PUT /me. A new phone or email is never saved by that call: each
/// one asks for a code first (the phone's code goes to the email, the email's
/// to the phone), one dialog after the other.
class EditProfileCubit extends Cubit<EditProfileState> {
  EditProfileCubit(this._repo, this._profile) : super(const EditProfileState());

  final ProfileRepository _repo;
  final ProfileCubit _profile;

  final _queue = <(ContactKind, String)>[];
  bool _confirmedAny = false;
  bool _savedFields = false;

  /// Local checks, the same as the register page.
  Map<SignupField, SignupIssue> _validate(EditProfileInput i) =>
      SignupValidator.validate(
        firstName: i.firstName,
        middleName: i.secondName,
        familyName: i.lastName,
        civilId: i.civilId,
        civilCountry: i.civilCountry,
        email: i.email,
        phone: i.phone,
        password: '',
        birthDate: i.birthDate,
        hasGender: true,
        agreed: true,
        requirePassword: false,
      );

  Future<void> save(EditProfileInput input) async {
    if (state.saving) return;
    final current = _profile.state.profile;
    if (current == null) return;

    final errors = _validate(input);
    if (errors.isNotEmpty) {
      emit(
        state.copyWith(
          errors: errors,
          attempt: state.attempt + 1,
          clearFailure: true,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        errors: const {},
        saving: true,
        clearFailure: true,
        clearPending: true,
      ),
    );
    _queue.clear();
    _confirmedAny = false;
    _savedFields = false;

    final email = input.email.trim();
    final civilChanged =
        input.civilId.trim() != current.civilId ||
        input.civilCountry != current.civilCountry;
    final addressChanged = input.address.trim() != current.address;
    final fieldsChanged =
        input.firstName.trim() != current.firstName ||
        input.secondName.trim() != current.secondName ||
        input.lastName.trim() != current.lastName ||
        input.gender != current.gender ||
        input.birthDate != current.birthDate ||
        civilChanged ||
        addressChanged;

    if (fieldsChanged) {
      final failure = await _profile.update(
        current.copyWith(
          firstName: input.firstName.trim(),
          secondName: input.secondName.trim(),
          lastName: input.lastName.trim(),
          gender: input.gender,
          birthDate: input.birthDate,
          civilId: input.civilId.trim(),
          civilCountry: input.civilCountry,
          address: input.address.trim(),
        ),
        sendCivil: civilChanged,
        sendAddress: addressChanged,
      );
      if (isClosed) return;
      if (failure != null) {
        _fail(failure);
        return;
      }
      _savedFields = true;
    }

    if (input.phone != kuwaitLocalPhone(current.phone)) {
      _queue.add((ContactKind.phone, input.phone));
    }
    if (email.toLowerCase() != current.email.toLowerCase()) {
      _queue.add((ContactKind.email, email));
    }
    await _next();
  }

  /// Asks the server for the code of the next change, or finishes.
  Future<void> _next() async {
    if (_queue.isEmpty) {
      emit(state.copyWith(saving: false, done: _savedFields || _confirmedAny));
      return;
    }
    final (kind, value) = _queue.removeAt(0);
    try {
      final challenge = switch (kind) {
        ContactKind.phone => await _repo.requestPhoneChange(value),
        ContactKind.email => await _repo.requestEmailChange(value),
      };
      if (isClosed) return;
      emit(
        state.copyWith(
          pending: ContactChange(
            kind: kind,
            value: value,
            challenge: challenge,
          ),
        ),
      );
    } catch (e, s) {
      developer.log('Contact change failed', error: e, stackTrace: s);
      if (!isClosed) _fail(_failure(e), field: kind);
    }
  }

  /// The code dialog closed: [verified] is true when the server confirmed it.
  Future<void> otpResult(bool verified) async {
    emit(state.copyWith(clearPending: true));
    if (!verified) {
      // What was confirmed stays; the unconfirmed change is dropped.
      _queue.clear();
      emit(state.copyWith(saving: false));
      if (_confirmedAny) await _profile.refresh();
      return;
    }
    _confirmedAny = true;
    await _profile.refresh();
    if (isClosed) return;
    await _next();
  }

  /// "غير موثّق · وثّق الآن": sends the verification link. Returns true when sent.
  Future<bool> sendVerification() async {
    try {
      await _repo.sendEmailVerification();
      return true;
    } catch (e, s) {
      developer.log('Email verification failed', error: e, stackTrace: s);
      return false;
    }
  }

  static Failure _failure(Object e) =>
      e is DioException ? Failure.fromDio(e) : const Failure(code: 'unknown');

  /// Puts a server failure on its field, or shows it as a toast.
  void _fail(Failure failure, {ContactKind? field}) {
    final errors = <SignupField, SignupIssue>{};
    if (failure.code == 'phone_taken') {
      errors[SignupField.phone] = SignupIssue.taken;
    }
    if (failure.code == 'email_taken') {
      errors[SignupField.email] = SignupIssue.taken;
    }
    for (final key in failure.fieldErrors.keys) {
      switch (key) {
        case 'civilId':
          errors[SignupField.civilId] = failure.status == 409
              ? SignupIssue.taken
              : SignupIssue.civilId;
        case 'email':
          errors.putIfAbsent(SignupField.email, () => SignupIssue.email);
        case 'phone':
          errors.putIfAbsent(SignupField.phone, () => SignupIssue.phone);
        case 'name.first':
          errors[SignupField.firstName] = SignupIssue.required;
        case 'name.middle':
          errors[SignupField.middleName] = SignupIssue.required;
        case 'name.family':
          errors[SignupField.familyName] = SignupIssue.required;
      }
    }
    _queue.clear();
    emit(
      state.copyWith(
        saving: false,
        errors: errors,
        attempt: state.attempt + 1,
        failure: errors.isEmpty ? failure : null,
        clearFailure: errors.isNotEmpty,
        // The fields saved before the failure are already on the server.
        done: false,
      ),
    );
  }
}
