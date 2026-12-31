import 'dart:developer' as developer;
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// A push's `data`: `event`, `reference` and `audience`.
typedef PushData = Map<String, dynamic>;

/// The device side of push notifications.
abstract interface class PushMessaging {
  /// The system permission dialog (shown once by the OS).
  Future<void> requestPermission();

  /// This device's token, or null when there is none to register.
  Future<String?> token();

  /// Stops this device's token: nothing sent to it arrives any more.
  Future<void> deleteToken();

  Stream<String> get tokenRefresh;

  /// Pushes that arrive while the app is open.
  Stream<PushData> get received;

  /// Pushes tapped while the app was in the background.
  Stream<PushData> get opened;

  /// The push whose tap started the app.
  Future<PushData?> initialOpened();
}

/// Without Firebase (tests, or a build without its config files).
class NoPushMessaging implements PushMessaging {
  const NoPushMessaging();

  @override
  Future<void> requestPermission() async {}

  @override
  Future<String?> token() async => null;

  @override
  Future<void> deleteToken() async {}

  @override
  Stream<String> get tokenRefresh => const Stream.empty();

  @override
  Stream<PushData> get received => const Stream.empty();

  @override
  Stream<PushData> get opened => const Stream.empty();

  @override
  Future<PushData?> initialOpened() async => null;
}

/// Firebase Cloud Messaging, configured by `google-services.json` /
/// `GoogleService-Info.plist`.
class FirebasePushMessaging implements PushMessaging {
  FirebasePushMessaging._();

  static Future<PushMessaging> create() async {
    try {
      await Firebase.initializeApp();
      // iOS hides a push while the app is open unless told otherwise.
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
            alert: true,
            badge: true,
            sound: true,
          );
      return FirebasePushMessaging._();
    } catch (e, s) {
      developer.log('Push is off', error: e, stackTrace: s);
      return const NoPushMessaging();
    }
  }

  FirebaseMessaging get _fcm => FirebaseMessaging.instance;

  @override
  Future<void> requestPermission() => _fcm.requestPermission();

  @override
  Future<String?> token() async {
    if (Platform.isIOS) {
      // FCM has no token until APNs has answered.
      for (var i = 0; await _fcm.getAPNSToken() == null; i++) {
        if (i == 5) return null;
        await Future<void>.delayed(const Duration(seconds: 1));
      }
    }
    return _fcm.getToken();
  }

  @override
  Future<void> deleteToken() => _fcm.deleteToken();

  @override
  Stream<String> get tokenRefresh => _fcm.onTokenRefresh;

  @override
  Stream<PushData> get received => FirebaseMessaging.onMessage.map(_data);

  @override
  Stream<PushData> get opened =>
      FirebaseMessaging.onMessageOpenedApp.map(_data);

  @override
  Future<PushData?> initialOpened() async {
    final message = await _fcm.getInitialMessage();
    return message == null ? null : _data(message);
  }

  static PushData _data(RemoteMessage m) => m.data;
}
