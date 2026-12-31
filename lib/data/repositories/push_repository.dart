import 'dart:developer' as developer;

import 'package:dio/dio.dart';

import '../datasources/push_messaging.dart';

/// Registers this device for pushes (`/device-token`). Push is an extra:
/// no method here throws, the in-app notifications work without it.
class PushRepository {
  PushRepository(this._dio, this._messaging);

  final Dio _dio;
  final PushMessaging _messaging;

  Future<void> requestPermission() =>
      _quietly('permission', _messaging.requestPermission);

  /// PUT /device-token for the signed-in account.
  Future<void> register() => _quietly('register', () async {
    final token = await _messaging.token();
    if (token == null) return;
    await _dio.put<void>('/device-token', data: {'token': token});
  });

  /// DELETE /device-token. Needs the session, so it comes before log out.
  Future<void> unregister() => _quietly('unregister', () async {
    final token = await _messaging.token();
    if (token == null) return;
    await _dio.delete<void>('/device-token', data: {'token': token});
  });

  /// After the session ended: drops the token, so the old account's pushes
  /// stop arriving even if [unregister] never reached the server.
  Future<void> forget() => _quietly('forget', _messaging.deleteToken);

  Stream<String> get tokenRefresh => _messaging.tokenRefresh;

  Stream<void> get received => _messaging.received.map((_) {});

  /// Notification ids of the pushes the user tapped.
  Stream<int?> get opened => _messaging.opened.map(noticeId);

  /// Null when the app was not started by a push.
  Future<int?> initialOpened() async {
    try {
      final data = await _messaging.initialOpened();
      return data == null ? null : noticeId(data);
    } catch (e, s) {
      developer.log('Initial push failed', error: e, stackTrace: s);
      return null;
    }
  }

  /// `reference: patient-notice:{id}`, or null for another reference.
  static int? noticeId(PushData data) {
    const prefix = 'patient-notice:';
    final reference = '${data['reference']}';
    return reference.startsWith(prefix)
        ? int.tryParse(reference.substring(prefix.length))
        : null;
  }

  Future<void> _quietly(String what, Future<void> Function() run) async {
    try {
      await run();
    } catch (e, s) {
      developer.log('Push $what failed', error: e, stackTrace: s);
    }
  }
}
