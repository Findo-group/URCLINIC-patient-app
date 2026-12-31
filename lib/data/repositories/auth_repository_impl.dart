import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../core/error/failure.dart';
import '../../core/storage/token_storage.dart';
import '../models/account.dart';
import '../models/register_params.dart';
import '../models/social_auth.dart';
import '../datasources/social_auth_datasource.dart';
import '../models/verification_challenge.dart';
import 'auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/account_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._tokens, this._social);

  final AuthRemoteDataSource _remote;
  final TokenStorage _tokens;
  final SocialAuthDataSource _social;

  SocialCredential? _pending;

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on DioException catch (e) {
      throw Failure.fromDio(e);
    } catch (e, stackTrace) {
      // Unexpected response shape, secure storage error, etc.
      debugPrint('Auth error: $e\n$stackTrace');
      throw const Failure(code: 'unknown');
    }
  }

  Future<Account> _session(Future<Json> Function() request) => _guard(() async {
    final json = await request();
    final account = AccountModel.fromJson(json['patient'] as Json);
    await _tokens.save(json['token'] as String);
    return account;
  });

  VerificationChallenge _challenge(Json j) => VerificationChallenge(
    challenge: j['challenge'] as String,
    expiresIn: j['expiresIn'] as int,
    channel: j['channel'] as String,
  );

  @override
  bool get appleAvailable => _social.appleAvailable;

  @override
  Future<SocialLoginResult> socialLogin(SocialProvider provider) =>
      _guard(() async {
        final credential = switch (provider) {
          SocialProvider.google => await _social.google(),
          SocialProvider.apple => await _social.apple(),
        };
        _pending = credential;
        return _socialRequest(credential);
      });

  @override
  Future<SocialLoginResult> socialRestore() => _guard(() async {
    final credential = _pending;
    if (credential == null) throw const Failure(code: 'unknown');
    return _socialRequest(credential, restore: true);
  });

  Future<SocialLoginResult> _socialRequest(
    SocialCredential credential, {
    bool restore = false,
  }) async {
    final res = await _remote.social(credential, restore: restore);
    if (res.status == 202) return _profileRequired(res.body, credential);
    final account = AccountModel.fromJson(res.body['patient'] as Json);
    await _tokens.save(res.body['token'] as String);
    return SocialSignedIn(account);
  }

  /// Reads the prefill tolerantly: fields may be at the top level or nested.
  SocialProfileRequired _profileRequired(Json body, SocialCredential c) {
    final data = body['profile'] is Map
        ? body['profile'] as Json
        : body['prefill'] is Map
        ? body['prefill'] as Json
        : body;
    final name = data['name'];
    String part(String key) =>
        (name is Map ? name[key] : data['${key}Name'])?.toString() ?? '';
    return SocialProfileRequired(
      provider: c.provider,
      signup: (body['signup'] ?? body['signupToken'])?.toString(),
      email: data['email']?.toString() ?? '',
      firstName: part('first').isNotEmpty ? part('first') : c.firstName ?? '',
      middleName: part('middle'),
      familyName: part('family').isNotEmpty
          ? part('family')
          : c.familyName ?? '',
    );
  }

  @override
  Future<VerificationChallenge> socialRegister(
    RegisterParams params,
    String? signup,
  ) => _guard(() async {
    final credential = _pending;
    if (credential == null) throw const Failure(code: 'unknown');
    return _challenge(await _remote.socialRegister(params, credential, signup));
  });

  @override
  Future<Account> login(String email, String password) =>
      _session(() => _remote.login(email, password));

  @override
  Future<Account> restoreAccount(String email, String password) =>
      _session(() => _remote.restore(email, password));

  @override
  Future<VerificationChallenge> register(RegisterParams params) =>
      _guard(() async => _challenge(await _remote.register(params)));

  @override
  Future<Account> verifyRegistration(String challenge, String code) =>
      _session(() => _remote.verify(challenge, code));

  @override
  Future<VerificationChallenge> resendCode(String challenge) =>
      _guard(() async => _challenge(await _remote.resend(challenge)));

  @override
  Future<void> forgotPassword(String email) =>
      _guard(() => _remote.forgotPassword(email));

  @override
  Future<void> verifyResetCode(String email, String code) =>
      _guard(() => _remote.verifyResetCode(email, code));

  @override
  Future<void> resetPassword(String email, String token, String password) =>
      _guard(() => _remote.resetPassword(email, token, password));

  @override
  Future<void> changePassword(String current, String next) =>
      _guard(() => _remote.changePassword(current, next));

  @override
  Future<SocialCredential> confirmWith(SocialProvider provider) =>
      _guard(() => _fresh(provider));

  Future<SocialCredential> _fresh(SocialProvider provider) =>
      switch (provider) {
        SocialProvider.google => _social.google(),
        SocialProvider.apple => _social.apple(),
      };

  @override
  Future<void> setFirstPassword(String next, SocialProvider provider) =>
      _guard(() async {
        final credential = await _fresh(provider);
        await _remote.setPasswordWithProvider(next, credential);
      });

  @override
  Future<DateTime?> deleteAccount({
    String? password,
    SocialProvider? provider,
  }) => _guard(() async {
    final credential = provider == null ? null : await _fresh(provider);
    final body = await _remote.deleteAccount(password: password, c: credential);
    _pending = null;
    await _tokens.clear();
    return DateTime.tryParse('${body['restoreUntil'] ?? ''}');
  });

  @override
  Future<Account?> currentAccount() async {
    if (await _tokens.read() == null) return null;
    return _guard(() async => AccountModel.fromJson(await _remote.me()));
  }

  @override
  Future<void> logout() async {
    try {
      await _guard(_remote.logout);
    } finally {
      _pending = null;
      await _social.signOut();
      await _tokens.clear();
    }
  }
}
