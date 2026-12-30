import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../core/error/failure.dart';
import '../models/social_auth.dart';

/// Native Google / Apple sign-in. Returns the credential the API verifies.
/// Throws [Failure] with code `social_cancelled` when the user backs out.
class SocialAuthDataSource {
  // Web client: the one the server verifies the idToken against.
  static const _googleServerClientId =
      '806243624278-jo6tkattgkd3tlam6jn1eng4dpkkdfhb.apps.googleusercontent.com';
  static const _googleIosClientId =
      '806243624278-2hvedluckucmi4nlk8e0a7ulh72539gg.apps.googleusercontent.com';

  Future<void>? _googleInit;

  bool get appleAvailable => Platform.isIOS || Platform.isMacOS;

  Future<void> _initGoogle() =>
      _googleInit ??= GoogleSignIn.instance.initialize(
        serverClientId: _googleServerClientId,
        clientId: Platform.isIOS ? _googleIosClientId : null,
      );

  Future<SocialCredential> google() async {
    try {
      await _initGoogle();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw const Failure(code: 'unknown');
      return SocialCredential(
        provider: SocialProvider.google,
        idToken: idToken,
      );
    } on GoogleSignInException catch (e) {
      debugPrint('Google sign-in: ${e.code} / ${e.description} / ${e.details}');
      // Android reports a rejected app registration as "canceled" with
      // "[16] Account reauth failed": that is an error, not a user cancel.
      final reauthFailed = '${e.description}'.contains('reauth failed');
      if (!reauthFailed &&
          (e.code == GoogleSignInExceptionCode.canceled ||
              e.code == GoogleSignInExceptionCode.interrupted)) {
        throw const Failure(code: 'social_cancelled');
      }
      throw const Failure(code: 'social_failed');
    }
  }

  Future<SocialCredential> apple() async {
    final rawNonce = _randomNonce();
    try {
      final result = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: sha256.convert(utf8.encode(rawNonce)).toString(),
      );
      return SocialCredential(
        provider: SocialProvider.apple,
        idToken: result.identityToken,
        authorizationCode: result.authorizationCode,
        nonce: rawNonce,
        firstName: result.givenName,
        familyName: result.familyName,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      debugPrint('Apple sign-in: ${e.code} / ${e.message}');
      if (e.code == AuthorizationErrorCode.canceled) {
        throw const Failure(code: 'social_cancelled');
      }
      throw const Failure(code: 'social_failed');
    }
  }

  Future<void> signOut() async {
    try {
      await _initGoogle();
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }

  static String _randomNonce([int length = 32]) {
    const chars =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => chars[random.nextInt(chars.length)],
    ).join();
  }
}
