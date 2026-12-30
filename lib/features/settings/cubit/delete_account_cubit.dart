import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/account.dart';
import '../../../data/models/social_auth.dart';
import '../../../data/repositories/auth_repository.dart';

enum DeleteAccountStatus { idle, submitting, done, failure }

class DeleteAccountState extends Equatable {
  const DeleteAccountState({
    this.status = DeleteAccountStatus.idle,
    this.failure,
  });

  final DeleteAccountStatus status;
  final Failure? failure;

  bool get isSubmitting => status == DeleteAccountStatus.submitting;

  @override
  List<Object?> get props => [status, failure];
}

/// "تأكيد طلب الحذف": asks the server to delete the account. An account with
/// a password confirms with it; one that only signs in with Google / Apple
/// confirms with that provider again.
class DeleteAccountCubit extends Cubit<DeleteAccountState> {
  DeleteAccountCubit(this._auth, this._account)
    : super(const DeleteAccountState());

  final AuthRepository _auth;
  final Account? _account;

  /// Whether the dialog must ask for the password.
  bool get needsPassword => _account?.hasPassword ?? true;

  SocialProvider get _provider {
    final providers = _account?.signInProviders ?? const <String>[];
    return providers.contains('apple') && !providers.contains('google')
        ? SocialProvider.apple
        : SocialProvider.google;
  }

  Future<void> submit(String password) async {
    if (state.isSubmitting) return;
    emit(const DeleteAccountState(status: DeleteAccountStatus.submitting));
    try {
      await _auth.deleteAccount(
        password: needsPassword ? password : null,
        provider: needsPassword ? null : _provider,
      );
      if (!isClosed) {
        emit(const DeleteAccountState(status: DeleteAccountStatus.done));
      }
    } on Failure catch (failure) {
      // Closing the Google / Apple sheet is not an error.
      if (isClosed) return;
      emit(
        failure.code == 'social_cancelled'
            ? const DeleteAccountState()
            : DeleteAccountState(
                status: DeleteAccountStatus.failure,
                failure: failure,
              ),
      );
    } catch (e, s) {
      developer.log('Delete account failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(
        const DeleteAccountState(
          status: DeleteAccountStatus.failure,
          failure: Failure(code: 'unknown'),
        ),
      );
    }
  }
}
