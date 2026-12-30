import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../core/utils/arabic_digits.dart';
import '../../../core/utils/external_launcher.dart';
import '../../../data/models/app_settings.dart';
import '../../../data/models/civil_country.dart';
import '../../../data/models/register_params.dart';
import '../../../data/models/social_auth.dart';
import '../../../data/models/verification_challenge.dart';
import '../../../data/repositories/app_settings_repository.dart';
import '../../../data/repositories/auth_repository.dart';
import 'signup_validator.dart';

enum SignupStatus { initial, submitting, success, failure }

class SignupState extends Equatable {
  const SignupState({
    this.birthDate,
    this.gender,
    this.civilCountry = CivilCountry.kw,
    this.agreed = false,
    this.status = SignupStatus.initial,
    this.errors = const {},
    this.challenge,
    this.failure,
    this.attempt = 0,
  });

  final DateTime? birthDate;
  final Gender? gender;
  final CivilCountry civilCountry;
  final bool agreed;
  final SignupStatus status;
  final Map<SignupField, SignupIssue> errors;
  final VerificationChallenge? challenge;
  final Failure? failure;

  /// Number of submit presses; lets the view react to every press.
  final int attempt;

  bool get isSubmitting => status == SignupStatus.submitting;

  SignupState copyWith({
    DateTime? birthDate,
    Gender? gender,
    CivilCountry? civilCountry,
    bool? agreed,
    SignupStatus? status,
    Map<SignupField, SignupIssue>? errors,
    VerificationChallenge? challenge,
    Failure? failure,
    bool clearFailure = false,
    bool clearChallenge = false,
    int? attempt,
  }) {
    return SignupState(
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      civilCountry: civilCountry ?? this.civilCountry,
      agreed: agreed ?? this.agreed,
      status: status ?? this.status,
      errors: errors ?? this.errors,
      challenge: clearChallenge ? null : challenge ?? this.challenge,
      failure: clearFailure ? null : failure ?? this.failure,
      attempt: attempt ?? this.attempt,
    );
  }

  @override
  List<Object?> get props => [
    birthDate,
    gender,
    civilCountry,
    agreed,
    status,
    errors,
    challenge,
    failure,
    attempt,
  ];
}

class SignupCubit extends Cubit<SignupState> {
  SignupCubit(this._auth, {this._settings, bool agreed = false, this.social})
    : super(SignupState(agreed: agreed)) {
    if (social case final profile?) {
      firstName.text = profile.firstName;
      middleName.text = profile.middleName;
      familyName.text = profile.familyName;
      email.text = profile.email;
    }
    // A "taken" error is stale as soon as the user edits that field.
    for (final entry in _serverFields.values) {
      _controllerOf(entry).addListener(() => _clearTaken(entry));
    }
  }

  final AuthRepository _auth;
  final AppSettingsRepository? _settings;

  /// "الشروط والأحكام" / "سياسة الخصوصية": the server's page, opened outside
  /// the app. False when there is no link or it cannot be opened.
  Future<bool> openLegal(LegalPage page) async {
    try {
      final url = (await _settings?.load())?.urlOf(page);
      return url != null && await ExternalLauncher.open(url);
    } catch (e, s) {
      developer.log('Legal page failed', error: e, stackTrace: s);
      return false;
    }
  }

  /// Set when the account comes from Google / Apple: the email is locked and
  /// there is no password.
  final SocialProfileRequired? social;
  bool get isSocial => social != null;

  /// The provider may return no email; then the user types it.
  bool get emailLocked => (social?.email ?? '').isNotEmpty;

  /// Server field names (response `errors` keys) mapped to form fields.
  static const _serverFields = {
    'email': SignupField.email,
    'phone': SignupField.phone,
    'civilId': SignupField.civilId,
  };

  final firstName = TextEditingController();
  final middleName = TextEditingController();
  final familyName = TextEditingController();
  final civilId = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();

  void setBirthDate(DateTime date) => emit(
    state.copyWith(birthDate: date, errors: _without(SignupField.birthDate)),
  );

  void setGender(Gender gender) => emit(
    state.copyWith(gender: gender, errors: _without(SignupField.gender)),
  );

  void setCivilCountry(CivilCountry country) => emit(
    state.copyWith(
      civilCountry: country,
      errors: _without(SignupField.civilId),
    ),
  );

  void setAgreed(bool value) =>
      emit(state.copyWith(agreed: value, errors: _without(SignupField.terms)));

  Future<void> submit() async {
    if (state.isSubmitting) return;

    final errors = _validate();
    emit(
      state.copyWith(
        status: SignupStatus.initial,
        errors: errors,
        clearFailure: true,
        clearChallenge: true,
        attempt: state.attempt + 1,
      ),
    );
    if (errors.isNotEmpty) return;

    emit(state.copyWith(status: SignupStatus.submitting));

    try {
      final params = _buildParams();
      final challenge = isSocial
          ? await _auth.socialRegister(params, social!.signup)
          : await _auth.register(params);
      if (isClosed) return;
      emit(state.copyWith(status: SignupStatus.success, challenge: challenge));
    } on Failure catch (failure) {
      _fail(failure);
    } catch (_) {
      _fail(const Failure(code: 'unknown'));
    }
  }

  Map<SignupField, SignupIssue> _validate() => SignupValidator.validate(
    firstName: firstName.text,
    middleName: middleName.text,
    familyName: familyName.text,
    civilId: civilId.text.westernDigits,
    civilCountry: state.civilCountry,
    email: email.text,
    phone: phone.text.westernDigits,
    password: password.text,
    birthDate: state.birthDate,
    hasGender: state.gender != null,
    agreed: state.agreed,
    requirePassword: !isSocial,
  );

  Map<SignupField, SignupIssue> _without(SignupField field) =>
      Map.of(state.errors)..remove(field);

  RegisterParams _buildParams() => RegisterParams(
    firstName: firstName.text.trim(),
    middleName: middleName.text.trim(),
    familyName: familyName.text.trim(),
    gender: state.gender == Gender.male ? 'male' : 'female',
    birthDate: state.birthDate!,
    civilId: civilId.text.trim().westernDigits,
    civilCountry: state.civilCountry,
    email: email.text.trim(),
    password: isSocial ? '' : password.text,
    phone: phone.text.trim().westernDigits,
    acceptTerms: state.agreed,
  );

  TextEditingController _controllerOf(SignupField field) => switch (field) {
    SignupField.email => email,
    SignupField.phone => phone,
    _ => civilId,
  };

  void _clearTaken(SignupField field) {
    if (isClosed || state.errors[field] != SignupIssue.taken) return;
    emit(state.copyWith(errors: _without(field)));
  }

  /// Field errors the server reported (e.g. `account_exists`).
  Map<SignupField, SignupIssue> _serverErrors(Failure failure) => {
    for (final entry in failure.fieldErrors.entries)
      ?_serverFields[entry.key]: SignupIssue.taken,
  };

  void _fail(Failure failure) {
    if (isClosed) return;
    final fieldErrors = failure.code == 'account_exists'
        ? _serverErrors(failure)
        : const <SignupField, SignupIssue>{};
    emit(
      state.copyWith(
        status: SignupStatus.failure,
        failure: failure,
        errors: {...state.errors, ...fieldErrors},
      ),
    );
  }

  @override
  Future<void> close() {
    for (final controller in [
      firstName,
      middleName,
      familyName,
      civilId,
      email,
      phone,
      password,
    ]) {
      controller.dispose();
    }
    return super.close();
  }
}
