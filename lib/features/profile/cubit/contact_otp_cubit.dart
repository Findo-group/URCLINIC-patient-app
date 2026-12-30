import 'dart:async';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/verification_challenge.dart';
import '../../../data/repositories/profile_repository.dart';
import 'edit_profile_cubit.dart';

enum ContactOtpStatus { idle, submitting, success, failure }

class ContactOtpState extends Equatable {
  const ContactOtpState({
    required this.challenge,
    this.code = '',
    this.secondsLeft = ContactOtpCubit.resendSeconds,
    this.status = ContactOtpStatus.idle,
    this.failure,
  });

  final VerificationChallenge challenge;
  final String code;
  final int secondsLeft;
  final ContactOtpStatus status;
  final Failure? failure;

  bool get isSubmitting => status == ContactOtpStatus.submitting;

  /// The server rejected the entered code (shown under the boxes).
  bool get codeRejected => failure?.code == 'invalid_code';

  ContactOtpState copyWith({
    VerificationChallenge? challenge,
    String? code,
    int? secondsLeft,
    ContactOtpStatus? status,
    Failure? failure,
    bool clearFailure = false,
  }) => ContactOtpState(
    challenge: challenge ?? this.challenge,
    code: code ?? this.code,
    secondsLeft: secondsLeft ?? this.secondsLeft,
    status: status ?? this.status,
    failure: clearFailure ? null : failure ?? this.failure,
  );

  @override
  List<Object?> get props => [
    challenge.challenge,
    code,
    secondsLeft,
    status,
    failure,
  ];
}

/// The 4-digit code dialog for one new phone or email.
class ContactOtpCubit extends Cubit<ContactOtpState> {
  ContactOtpCubit(this._repo, this.change)
    : super(ContactOtpState(challenge: change.challenge)) {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isClosed && state.secondsLeft > 0) {
        emit(state.copyWith(secondsLeft: state.secondsLeft - 1));
      }
    });
  }

  static const length = 4;
  static const resendSeconds = 30;

  final ProfileRepository _repo;
  final ContactChange change;
  late final Timer _timer;

  void setCode(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    final code = digits.length > length ? digits.substring(0, length) : digits;
    emit(state.copyWith(code: code, clearFailure: true));
  }

  Future<void> verify() async {
    if (state.isSubmitting || state.code.length != length) return;
    emit(
      state.copyWith(status: ContactOtpStatus.submitting, clearFailure: true),
    );
    try {
      final id = state.challenge.challenge;
      switch (change.kind) {
        case ContactKind.phone:
          await _repo.verifyPhoneChange(id, state.code);
        case ContactKind.email:
          await _repo.verifyEmailChange(change.value, id, state.code);
      }
      if (!isClosed) emit(state.copyWith(status: ContactOtpStatus.success));
    } catch (e) {
      _fail(e);
    }
  }

  Future<void> resend() async {
    if (state.isSubmitting || state.secondsLeft > 0) return;
    emit(
      state.copyWith(status: ContactOtpStatus.submitting, clearFailure: true),
    );
    try {
      final id = state.challenge.challenge;
      final challenge = switch (change.kind) {
        ContactKind.phone => await _repo.resendPhoneCode(id),
        ContactKind.email => await _repo.resendEmailCode(id),
      };
      if (!isClosed) {
        emit(
          state.copyWith(
            challenge: challenge,
            code: '',
            secondsLeft: resendSeconds,
            status: ContactOtpStatus.idle,
          ),
        );
      }
    } catch (e) {
      _fail(e);
    }
  }

  void _fail(Object e) {
    if (isClosed) return;
    emit(
      state.copyWith(
        status: ContactOtpStatus.failure,
        failure: e is DioException
            ? Failure.fromDio(e)
            : const Failure(code: 'unknown'),
      ),
    );
  }

  @override
  Future<void> close() {
    _timer.cancel();
    return super.close();
  }
}
