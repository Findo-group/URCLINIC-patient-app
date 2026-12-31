import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/models/patient.dart';
import 'package:urclinic_patient_app/data/repositories/api_appointment_repository.dart';

import 'support/fake_api.dart';

void main() {
  test('a hidden branch keeps its name from the appointment', () async {
    // GET /branches/1 answers 404: the branch is no longer published.
    final api = FakeApi({
      'GET /appointments/7': const FakeReply({
        'id': 7,
        'branchId': 1,
        'doctorId': 1,
        'day': '2027-01-03',
        'time': '09:30',
        'status': 'confirmed',
        'branch': {
          'id': 1,
          'clinicName': {'ar': 'عيادة', 'en': 'Clinic'},
          'name': {'ar': 'السالمية', 'en': 'Salmiya'},
          'phone': '22222222',
          'mapsUrl': 'https://maps.google.com/?q=29.3,48.0',
        },
        'offer': {
          'id': 1,
          'discountType': 'percent',
          'discount': 20,
          'text': null,
          'from': '2026-12-26',
          'to': '2027-01-25',
          'speciality': {
            'id': 1,
            'name': {'ar': 'تقويم', 'en': 'Braces'},
          },
          'services': [
            {
              'id': 1,
              'name': {'ar': 'تقويم شفاف', 'en': 'Aligners'},
            },
          ],
        },
        'patient': {
          'isSelf': false,
          'relationship': 'children',
          'name': {'ar': 'عمر', 'en': 'Omar'},
        },
      }),
    });
    final a = await ApiAppointmentRepository(api.dio()).byNumber(7);
    expect(a.clinicLabel, 'عيادة – السالمية');
    expect(a.clinicPhone, '22222222');
    expect(a.mapsUrl, 'https://maps.google.com/?q=29.3,48.0');
    expect(a.dependantName, 'عمر');
    expect(a.relationship, Relationship.children);
    expect(a.offer?.title, 'تقويم');
    expect(a.offer?.discountLabel, '20');
    expect(a.offer?.services, ['تقويم شفاف']);
  });
}
