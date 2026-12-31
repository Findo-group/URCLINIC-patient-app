import 'dart:async';
import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/repositories/auth_repository.dart';

enum ResetPasswordStep { code, password, done }

/// Why the new password was not sent.
enum NewPasswordIssue { tooShort, mismatch }

class ResetPasswordState extends Equatable {
  const ResetPasswordState({
    this.step = ResetPasswordStep.code,
    this.code = '',
    this.secondsLeft = ResetPasswordCubit.resendSeconds,
    this.busy = false,
    this.issue,
    this.failure,
  });

  final ResetPasswordStep step;
  final String code;
  final int secondsLeft;
  final bool busy;
  final NewPasswordIssue? issue;
  final Failure? failure;

  /// The server rejected the code (shown under the boxes).
  bool get codeRejected => failure?.code == 'invalid_token';

  ResetPasswordState copyWith({
    ResetPasswordStep? step,
    String? code,
    int? secondsLeft,
    bool? busy,
    NewPasswordIssue? issue,
    Failure? failure,
    bool clearErrors = false,
  }) => ResetPasswordState(
    step: step ?? this.step,
    code: code ?? this.code,
    secondsLeft: secondsLeft ?? this.secondsLeft,
    busy: busy ?? this.busy,
    issue: clearErrors ? null : issue ?? this.issue,
    failure: clearErrors ? null : failure ?? this.failure,
  );

  @override
  List<Object?> get props => [step, code, secondsLeft, busy, issue, failure];
}

/// "نسيت كلمة المرور" after the email: the emailed code, then the new
/// password.
class ResetPasswordCubit extends Cubit<ResetPasswordState> {
  ResetPasswordCubit(this._auth, {required this.email})
    : super(const ResetPasswordState()) {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isClosed && state.secondsLeft > 0) {
        emit(state.copyWith(secondsLeft: state.secondsLeft - 1));
      }
    });
  }

  static const length = 6;
  static const resendSeconds = 30;
  static const minPasswordLength = 8;

  final AuthRepository _auth;
  final String email;
  late final Timer _timer;

  void setCode(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    final code = digits.length > length ? digits.substring(0, length) : digits;
    emit(state.copyWith(code: code, clearErrors: true));
  }

  Future<void> verify() async {
    if (state.code.length != length) return;
    await _run(() async {
      await _auth.verifyResetCode(email, state.code);
      return state.copyWith(step: ResetPasswordStep.password);
    });
  }

  Future<void> resend() async {
    if (state.secondsLeft > 0) return;
    await _run(() async {
      await _auth.forgotPassword(email);
      return state.copyWith(code: '', secondsLeft: resendSeconds);
    });
  }

  Future<void> submit(String password, String confirmation) async {
    final issue = password.length < minPasswordLength
        ? NewPasswordIssue.tooShort
        : password != confirmation
        ? NewPasswordIssue.mismatch
        : null;
    if (issue != null) {
      emit(state.copyWith(clearErrors: true).copyWith(issue: issue));
      return;
    }
    await _run(() async {
      await _auth.resetPassword(email, state.code, password);
      return state.copyWith(step: ResetPasswordStep.done);
    });
  }

  /// One request at a time. A code that stopped being valid goes back to the
  /// code step.
  Future<void> _run(Future<ResetPasswordState> Function() request) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true, clearErrors: true));
    try {
      final next = await request();
      if (!isClosed) emit(next.copyWith(busy: false, clearErrors: true));
    } catch (e, s) {
      developer.log('Password reset failed', error: e, stackTrace: s);
      if (isClosed) return;
      final failure = e is Failure ? e : const Failure(code: 'unknown');
      emit(
        state.copyWith(
          step: failure.code == 'invalid_token' ? ResetPasswordStep.code : null,
          busy: false,
          failure: failure,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _timer.cancel();
    return super.close();
  }
}
