import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/core/router/app_routes.dart';
import 'package:urclinic_patient_app/data/datasources/push_messaging.dart';
import 'package:urclinic_patient_app/data/repositories/api_notification_repository.dart';
import 'package:urclinic_patient_app/data/repositories/push_repository.dart';
import 'package:urclinic_patient_app/features/notifications/cubit/push_cubit.dart';

import 'support/fake_api.dart';

class _Messaging extends NoPushMessaging {
  final taps = StreamController<PushData>();

  @override
  Future<String?> token() async => 'fcm-1';

  @override
  Stream<PushData> get opened => taps.stream;
}

FakeApi _api() => FakeApi({
  'PUT /device-token': const FakeReply(null, status: 204),
  'DELETE /device-token': const FakeReply(null, status: 204),
  'GET /notifications/5': const FakeReply({
    'id': 5,
    'kind': 'broadcast',
    'payload': {'title': 'إعلان', 'body': 'نص'},
    'createdAt': '2026-12-31T10:00:00Z',
    'seen': false,
  }),
  'POST /notifications/5/seen': const FakeReply(null, status: 204),
});

void main() {
  test('the token is registered and removed', () async {
    final api = _api();
    final repo = PushRepository(api.dio(), _Messaging());
    await repo.register();
    await repo.unregister();
    expect(api.to('PUT /device-token').single.data, {'token': 'fcm-1'});
    expect(api.to('DELETE /device-token').single.data, {'token': 'fcm-1'});
  });

  test('a tapped push opens its notification and marks it seen', () async {
    final api = _api();
    final messaging = _Messaging();
    final cubit = PushCubit(
      PushRepository(api.dio(), messaging),
      ApiNotificationRepository(api.dio()),
    );
    await cubit.start();
    messaging.taps.add({'reference': 'patient-notice:5'});
    final state = await cubit.stream.firstWhere((s) => s.link != null);
    expect(state.link, AppRoutes.home);
    expect(api.to('POST /notifications/5/seen'), hasLength(1));
    await cubit.close();
  });

  test('an unreadable push opens the notifications list', () async {
    final messaging = _Messaging();
    final cubit = PushCubit(
      PushRepository(_api().dio(), messaging),
      ApiNotificationRepository(_api().dio()),
    );
    await cubit.start();
    messaging.taps.add({'reference': 'patient-notice:9'});
    final state = await cubit.stream.firstWhere((s) => s.link != null);
    expect(state.link, AppRoutes.notifications);
    await cubit.close();
  });
}
