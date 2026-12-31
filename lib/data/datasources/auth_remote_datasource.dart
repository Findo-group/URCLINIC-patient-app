import 'package:dio/dio.dart';

import '../models/register_params.dart';
import '../models/social_auth.dart';

typedef Json = Map<String, dynamic>;

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._dio);
  final Dio _dio;

  Future<Json> _post(String path, [Json? body]) async {
    final res = await _dio.post<dynamic>(path, data: body);
    return res.data is Map ? res.data as Json : <String, dynamic>{};
  }

  /// Returns the status code too: 200 = signed in, 202 = profile required.
  Future<({int status, Json body})> social(
    SocialCredential c, {
    bool restore = false,
  }) async {
    final res = await _dio.post<dynamic>(
      '/auth/social',
      data: {
        'provider': c.provider.name,
        'idToken': ?c.idToken,
        'authorizationCode': ?c.authorizationCode,
        'nonce': ?c.nonce,
        if (restore) 'restore': true,
      },
      options: Options(
        validateStatus: (s) => s != null && (s == 200 || s == 202),
      ),
    );
    return (
      status: res.statusCode ?? 200,
      body: res.data is Map ? res.data as Json : <String, dynamic>{},
    );
  }

  Future<Json> socialRegister(
    RegisterParams p,
    SocialCredential c,
    String? signup,
  ) => _post('/auth/social/register', {
    'provider': c.provider.name,
    'idToken': ?c.idToken,
    'authorizationCode': ?c.authorizationCode,
    'nonce': ?c.nonce,
    'signup': ?signup,
    'name': {
      'first': p.firstName,
      'middle': p.middleName,
      'family': p.familyName,
    },
    'gender': p.gender,
    'birthDate': p.birthDate.toIso8601String().substring(0, 10),
    'civilId': p.civilId,
    'civilCountry': p.civilCountry.code,
    'email': p.email,
    'phone': p.phone,
    'acceptTerms': p.acceptTerms,
  });

  Future<Json> login(String email, String password) =>
      _post('/login', {'email': email, 'password': password});

  Future<Json> restore(String email, String password) =>
      _post('/account/restore', {'email': email, 'password': password});

  Future<Json> register(RegisterParams p) => _post('/register', {
    'name': {
      'first': p.firstName,
      'middle': p.middleName,
      'family': p.familyName,
    },
    'gender': p.gender,
    'birthDate': p.birthDate.toIso8601String().substring(0, 10),
    'civilId': p.civilId,
    'civilCountry': p.civilCountry.code,
    'email': p.email,
    'password': p.password,
    'phone': p.phone,
    'acceptTerms': p.acceptTerms,
  });

  Future<Json> verify(String challenge, String code) =>
      _post('/register/verify', {'challenge': challenge, 'code': code});

  Future<Json> resend(String challenge) =>
      _post('/register/resend', {'challenge': challenge});

  Future<void> forgotPassword(String email) =>
      _post('/password/forgot', {'email': email});

  Future<void> verifyResetCode(String email, String token) =>
      _post('/password/verify', {'email': email, 'token': token});

  Future<void> resetPassword(String email, String token, String password) =>
      _post('/password/reset', {
        'email': email,
        'token': token,
        'password': password,
      });

  Future<void> changePassword(String current, String next) => _dio.put<dynamic>(
    '/me/password',
    data: {'currentPassword': current, 'password': next},
  );

  /// PUT /me/password for an account without a password: the fresh provider
  /// token replaces the current password.
  Future<void> setPasswordWithProvider(String next, SocialCredential c) =>
      _dio.put<dynamic>(
        '/me/password',
        data: {
          'password': next,
          'provider': c.provider.name,
          'idToken': ?c.idToken,
          'nonce': ?c.nonce,
        },
      );

  /// DELETE /me: [password], or a fresh provider token [c]. The body is empty
  /// on servers that answer 204.
  Future<Json> deleteAccount({String? password, SocialCredential? c}) async {
    final res = await _dio.delete<dynamic>(
      '/me',
      data: {
        'password': ?password,
        if (c != null) ...{
          'provider': c.provider.name,
          'idToken': ?c.idToken,
          'nonce': ?c.nonce,
        },
      },
    );
    return res.data is Map ? res.data as Json : <String, dynamic>{};
  }

  Future<Json> me() async => (await _dio.get<Json>('/me')).data!;

  Future<void> logout() => _post('/logout');
}
