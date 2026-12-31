import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../core/utils/phone_validation.dart';
import '../../../data/models/civil_country.dart';
import '../../../data/models/patient.dart';
import '../../../data/models/verification_challenge.dart';
import '../../../data/models/account.dart';
import '../../../data/repositories/auth_repository.dart';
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

/// What differs from the saved profile.
class ProfileChanges {
  const ProfileChanges({
    required this.details,
    required this.email,
    required this.phone,
  });

  factory ProfileChanges.of(EditProfileInput i, UserProfile p) =>
      ProfileChanges(
        details:
            i.firstName.trim() != p.firstName.trim() ||
            i.secondName.trim() != p.secondName.trim() ||
            i.lastName.trim() != p.lastName.trim() ||
            i.gender != p.gender ||
            i.birthDate != p.birthDate ||
            i.civilId.trim() != p.civilId ||
            i.civilCountry != p.civilCountry ||
            i.address.trim() != p.address.trim(),
        email: i.email.trim().toLowerCase() != p.email.toLowerCase(),
        phone: i.phone != kuwaitLocalPhone(p.phone),
      );

  /// Anything saved with PUT /me.
  final bool details;
  final bool email;
  final bool phone;

  bool get any => details || email || phone;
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

/// The new [email] waiting for the current password (the password dialog).
class PasswordRequest extends Equatable {
  const PasswordRequest({
    required this.email,
    required this.attempt,
    this.wrong = false,
  });

  final String email;

  /// Grows with each request, so the dialog opens again.
  final int attempt;

  /// The password given last was rejected.
  final bool wrong;

  @override
  List<Object?> get props => [email, attempt, wrong];
}

class EditProfileState extends Equatable {
  const EditProfileState({
    this.errors = const {},
    this.serverErrors = const {},
    this.attempt = 0,
    this.saving = false,
    this.pending,
    this.done = false,
    this.failure,
    this.passwordRequest,
  });

  /// Set while the password dialog must be on screen.
  final PasswordRequest? passwordRequest;

  /// Field → why it is invalid (local checks and server answers).
  final Map<SignupField, SignupIssue> errors;

  /// The server's own words for a field, shown instead of the app's.
  final Map<SignupField, String> serverErrors;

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
    Map<SignupField, String>? serverErrors,
    int? attempt,
    bool? saving,
    ContactChange? pending,
    bool clearPending = false,
    bool? done,
    Failure? failure,
    bool clearFailure = false,
    PasswordRequest? passwordRequest,
    bool clearPasswordRequest = false,
  }) => EditProfileState(
    errors: errors ?? this.errors,
    serverErrors: serverErrors ?? this.serverErrors,
    attempt: attempt ?? this.attempt,
    saving: saving ?? this.saving,
    pending: clearPending ? null : pending ?? this.pending,
    done: done ?? this.done,
    failure: clearFailure ? null : failure ?? this.failure,
    passwordRequest: clearPasswordRequest
        ? null
        : passwordRequest ?? this.passwordRequest,
  );

  @override
  List<Object?> get props => [
    errors,
    serverErrors,
    attempt,
    saving,
    pending,
    done,
    failure,
    passwordRequest,
  ];
}

/// Edit profile (page 17). Name, gender, birth date, civil ID and address are
/// saved with PUT /me. A new phone or email is never saved by that call: it
/// asks for a code first (sent to the new value), and only one of the two can
/// change in a save. A new email also needs the current password, or a fresh Google /
/// Apple sign-in for an account without one.
class EditProfileCubit extends Cubit<EditProfileState> {
  EditProfileCubit(this._repo, this._profile, {this._account, this._auth})
    : super(const EditProfileState());

  final ProfileRepository _repo;
  final Account? _account;
  final AuthRepository? _auth;
  int _passwordAttempt = 0;
  final ProfileCubit _profile;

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

    final changes = ProfileChanges.of(input, current);
    if (!changes.any) return;

    final errors = {
      ..._validate(input),
      if (changes.phone && !isKuwaitMobile(input.phone))
        SignupField.phone: SignupIssue.phoneMobile,
      if (changes.phone && changes.email)
        SignupField.email: SignupIssue.oneContact,
    };
    if (errors.isNotEmpty) {
      emit(
        state.copyWith(
          errors: errors,
          serverErrors: const {},
          attempt: state.attempt + 1,
          clearFailure: true,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        errors: const {},
        serverErrors: const {},
        saving: true,
        clearFailure: true,
        clearPending: true,
        clearPasswordRequest: true,
      ),
    );

    if (changes.details) {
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
        sendCivil:
            input.civilId.trim() != current.civilId ||
            input.civilCountry != current.civilCountry,
        sendAddress: input.address.trim() != current.address,
      );
      if (isClosed) return;
      if (failure != null) {
        _fail(failure);
        return;
      }
    }

    final email = input.email.trim();
    if (changes.phone) {
      await _requestCode(ContactKind.phone, input.phone);
    } else if (!changes.email) {
      emit(state.copyWith(saving: false, done: true));
    } else if (_account?.hasPassword ?? true) {
      _askPassword(email);
    } else {
      await _requestCode(ContactKind.email, email);
    }
  }

  void _askPassword(String email, {bool wrong = false}) => emit(
    state.copyWith(
      passwordRequest: PasswordRequest(
        email: email,
        attempt: ++_passwordAttempt,
        wrong: wrong,
      ),
    ),
  );

  /// The password dialog closed; null when the user dismissed it.
  Future<void> emailPassword(String? password) async {
    final request = state.passwordRequest;
    if (request == null) return;
    emit(state.copyWith(clearPasswordRequest: true));
    if (password == null) return _cancel();
    await _requestCode(ContactKind.email, request.email, password: password);
  }

  Future<void> _requestCode(
    ContactKind kind,
    String value, {
    String? password,
  }) async {
    try {
      final challenge = switch (kind) {
        ContactKind.phone => await _repo.requestPhoneChange(value),
        ContactKind.email => await _repo.requestEmailChange(
          value,
          password: password,
          proof: password == null
              ? await _auth?.confirmWith(_account!.confirmingProvider)
              : null,
        ),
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
      if (isClosed) return;
      final failure = e is Failure ? e : _failure(e);
      // Closing the Google / Apple sheet is not an error.
      if (failure.code == 'social_cancelled') return _cancel();
      if (password != null &&
          (failure.code == 'invalid_credentials' ||
              failure.fieldErrors.containsKey('currentPassword'))) {
        return _askPassword(value, wrong: true);
      }
      _fail(failure, field: kind);
    }
  }

  /// The code dialog closed: [verified] is true when the server confirmed it.
  Future<void> otpResult(bool verified) async {
    emit(state.copyWith(clearPending: true));
    if (!verified) return _cancel();
    await _profile.refresh();
    if (isClosed) return;
    emit(state.copyWith(saving: false, done: true));
  }

  /// The unconfirmed change is dropped; saved fields stay.
  void _cancel() => emit(state.copyWith(saving: false));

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
    final serverErrors = <SignupField, String>{
      SignupField.email: ?failure.fieldErrors['email'],
      SignupField.phone: ?failure.fieldErrors['phone'],
    };
    emit(
      state.copyWith(
        saving: false,
        errors: errors,
        serverErrors: serverErrors,
        attempt: state.attempt + 1,
        failure: errors.isEmpty ? failure : null,
        clearFailure: errors.isNotEmpty,
        // The fields saved before the failure are already on the server.
        done: false,
      ),
    );
  }
}
