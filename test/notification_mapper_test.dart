import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/models/app_notification.dart';
import 'package:urclinic_patient_app/data/utils/notification_mapper.dart';

AppNotification _map(String kind, [Map<String, dynamic> payload = const {}]) =>
    NotificationMapper.map({
      'id': 1,
      'kind': kind,
      'payload': {'appointmentId': 7, ...payload},
      'createdAt': '2027-01-01 10:00:00',
      'seen': false,
    }, 'ar');

void main() {
  test('a cancellation follows `by`; no `by` means the clinic', () {
    final mine = _map('appointment_cancelled', {
      'by': 'patient',
      'reason': null,
    });
    expect(mine.type, NotificationType.cancelled);
    expect(mine.reason, isNull);

    final clinic = _map('appointment_cancelled', {
      'by': 'clinic',
      'reason': 'الطبيب في إجازة',
    });
    expect(clinic.type, NotificationType.clinicCancelled);
    expect(clinic.reason, 'الطبيب في إجازة');
    expect(clinic.deepLink, contains('number=7'));

    final old = _map('appointment_cancelled', {'reason': ''});
    expect(old.type, NotificationType.clinicCancelled);
    expect(old.reason, isNull);
  });

  test('reminder, broadcast and unknown kinds', () {
    final reminder = _map('appointment_reminder', {
      'title': 'تذكير',
      'body': 'موعدك بكرة',
    });
    expect(reminder.type, NotificationType.reminder);
    expect(reminder.body, 'موعدك بكرة');
    expect(reminder.deepLink, contains('number=7'));

    expect(_map('broadcast').type, NotificationType.admin);
    expect(_map('something_new').type, NotificationType.unknown);
    expect(_map('something_new').deepLink, isNull);
  });
}
