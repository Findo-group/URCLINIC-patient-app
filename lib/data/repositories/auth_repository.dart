import '../models/account.dart';
import '../models/register_params.dart';
import '../models/social_auth.dart';
import '../models/verification_challenge.dart';

/// All methods throw Failure on error.
abstract class AuthRepository {
  bool get appleAvailable;

  /// Native sign-in then `POST /auth/social`. The credential is kept so
  /// [socialRestore] / [socialRegister] can reuse it without a second prompt.
  Future<SocialLoginResult> socialLogin(SocialProvider provider);
  Future<SocialLoginResult> socialRestore();
  Future<VerificationChallenge> socialRegister(
    RegisterParams params,
    String? signup,
  );
  Future<Account> login(String email, String password);
  Future<Account> restoreAccount(String email, String password);
  Future<VerificationChallenge> register(RegisterParams params);
  Future<Account> verifyRegistration(String challenge, String code);
  Future<VerificationChallenge> resendCode(String challenge);
  Future<void> forgotPassword(String email);

  /// Checks the emailed [code] without using it.
  Future<void> verifyResetCode(String email, String code);
  Future<void> resetPassword(String email, String token, String password);
  Future<void> changePassword(String current, String next);

  /// A fresh token from [provider], proving who holds an account that has no
  /// password.
  Future<SocialCredential> confirmWith(SocialProvider provider);

  /// First password of a Google / Apple account: asks the provider again.
  Future<void> setFirstPassword(String next, SocialProvider provider);

  /// Deletes the account with [password], or by asking [provider] again.
  /// Returns the last moment it can be restored, or null when the server does
  /// not say.
  Future<DateTime?> deleteAccount({String? password, SocialProvider? provider});
  Future<Account?> currentAccount();
  Future<void> logout();
}
