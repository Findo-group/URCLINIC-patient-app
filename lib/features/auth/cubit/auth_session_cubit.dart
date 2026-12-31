import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/account.dart';
import '../../../data/repositories/auth_repository.dart';

enum AuthSessionStatus { checking, unauthenticated, authenticated, failed }

class AuthSessionState extends Equatable {
  const AuthSessionState._({
    required this.status,
    this.account,
    this.failure,
    this.loggingOut = false,
  });

  const AuthSessionState.checking()
    : this._(status: AuthSessionStatus.checking);
  const AuthSessionState.unauthenticated()
    : this._(status: AuthSessionStatus.unauthenticated);
  const AuthSessionState.authenticated(Account account)
    : this._(status: AuthSessionStatus.authenticated, account: account);
  const AuthSessionState.failed(Failure failure)
    : this._(status: AuthSessionStatus.failed, failure: failure);

  final AuthSessionStatus status;
  final Account? account;
  final Failure? failure;
  final bool loggingOut;

  AuthSessionState copyWith({bool? loggingOut}) => AuthSessionState._(
    status: status,
    account: account,
    failure: failure,
    loggingOut: loggingOut ?? this.loggingOut,
  );

  @override
  List<Object?> get props => [status, account, failure, loggingOut];
}

class AuthSessionCubit extends Cubit<AuthSessionState> {
  AuthSessionCubit(this._auth, {this.beforeLogout})
    : super(const AuthSessionState.checking());

  final AuthRepository _auth;

  /// Work that still needs the session (removing the push token).
  final Future<void> Function()? beforeLogout;

  Future<void> restoreSession() async {
    emit(const AuthSessionState.checking());
    try {
      final account = await _auth.currentAccount();
      if (isClosed) return;
      emit(
        account == null
            ? const AuthSessionState.unauthenticated()
            : AuthSessionState.authenticated(account),
      );
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          failure.status == 401 || failure.code == 'invalid_credentials'
              ? const AuthSessionState.unauthenticated()
              : AuthSessionState.failed(failure),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(const AuthSessionState.failed(Failure(code: 'unknown')));
      }
    }
  }

  void authenticate(Account account) {
    emit(AuthSessionState.authenticated(account));
  }

  void expire() {
    emit(const AuthSessionState.unauthenticated());
  }

  Future<void> logout() async {
    if (state.loggingOut) return;
    emit(state.copyWith(loggingOut: true));
    try {
      await beforeLogout?.call();
      await _auth.logout();
    } catch (_) {
      // The repository clears local credentials even if the server is offline.
    } finally {
      if (!isClosed) emit(const AuthSessionState.unauthenticated());
    }
  }
}
