import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/account.dart';
import '../../../data/models/social_auth.dart';
import '../../../data/repositories/auth_repository.dart';
import 'login_state.dart';

export 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._auth) : super(const LoginState());

  final AuthRepository _auth;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<void> login({required String email, required String password}) =>
      _submit(email, password, _auth.login);

  /// For accounts that are pending deletion.
  Future<void> restoreAccount({
    required String email,
    required String password,
  }) => _submit(email, password, _auth.restoreAccount);

  bool get appleAvailable => _auth.appleAvailable;

  Future<void> socialLogin(SocialProvider provider) =>
      _social(() => _auth.socialLogin(provider));

  /// Retries the last social sign-in for an account pending deletion.
  Future<void> restoreSocial() => _social(_auth.socialRestore);

  Future<void> _social(Future<SocialLoginResult> Function() request) async {
    if (state.isSubmitting) return;
    emit(const LoginState(status: LoginStatus.submitting, social: true));
    try {
      final result = await request();
      if (isClosed) return;
      emit(switch (result) {
        SocialSignedIn(:final account) => LoginState(
          status: LoginStatus.success,
          account: account,
          social: true,
        ),
        final SocialProfileRequired profile => LoginState(
          status: LoginStatus.profileRequired,
          profile: profile,
          social: true,
        ),
      });
    } on Failure catch (failure) {
      if (isClosed) return;
      // The user closed the Google / Apple sheet: not an error.
      if (failure.code == 'social_cancelled') {
        emit(const LoginState());
        return;
      }
      emit(
        LoginState(status: LoginStatus.failure, failure: failure, social: true),
      );
    }
  }

  Future<void> _submit(
    String email,
    String password,
    Future<Account> Function(String email, String password) request,
  ) async {
    if (state.isSubmitting) return;

    final trimmedEmail = email.trim();
    final emailIssue = _validateEmail(trimmedEmail);
    final passwordMissing = password.isEmpty;

    if (emailIssue != null || passwordMissing) {
      emit(
        LoginState(emailIssue: emailIssue, passwordMissing: passwordMissing),
      );
      return;
    }

    emit(const LoginState(status: LoginStatus.submitting));

    try {
      final account = await request(trimmedEmail, password);
      if (isClosed) return;
      emit(LoginState(status: LoginStatus.success, account: account));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(LoginState(status: LoginStatus.failure, failure: failure));
    }
  }

  EmailIssue? _validateEmail(String email) {
    if (email.isEmpty) return EmailIssue.empty;
    if (!_emailPattern.hasMatch(email)) return EmailIssue.invalid;
    return null;
  }
}
