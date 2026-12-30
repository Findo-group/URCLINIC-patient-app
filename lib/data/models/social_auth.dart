import 'account.dart';

enum SocialProvider { google, apple }

/// Credential returned by the native Google / Apple sign-in.
class SocialCredential {
  const SocialCredential({
    required this.provider,
    this.idToken,
    this.authorizationCode,
    this.nonce,
    this.firstName,
    this.familyName,
  });

  final SocialProvider provider;
  final String? idToken;

  /// Apple only.
  final String? authorizationCode;

  /// Apple only: the raw nonce (its SHA-256 was sent to Apple).
  final String? nonce;

  /// Apple only: provided on the first sign-in only.
  final String? firstName, familyName;
}

/// What the server answered to `POST /auth/social`.
sealed class SocialLoginResult {
  const SocialLoginResult();
}

class SocialSignedIn extends SocialLoginResult {
  const SocialSignedIn(this.account);
  final Account account;
}

/// 202 `profile_required`: new account, the user must complete the profile.
class SocialProfileRequired extends SocialLoginResult {
  const SocialProfileRequired({
    required this.provider,
    required this.signup,
    required this.email,
    this.firstName = '',
    this.middleName = '',
    this.familyName = '',
  });

  /// The account the user signed in with.
  final SocialProvider provider;

  /// Token echoed back to `POST /auth/social/register`.
  final String? signup;
  final String email, firstName, middleName, familyName;
}
