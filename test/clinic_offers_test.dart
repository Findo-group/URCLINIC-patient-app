import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/repositories/api_clinic_repository.dart';

import 'support/fake_api.dart';

Map<String, dynamic> _branch(int id, int clinicId) => {
  'id': id,
  'clinicId': clinicId,
  'clinicName': {'ar': 'عيادة', 'en': 'Clinic'},
  'offers': [
    {'id': id * 10, 'discount': 20, 'to': '2099-01-01'},
  ],
};

void main() {
  test('clinic offers: every branch of the same clinic, no other', () async {
    final api = FakeApi({
      'GET /branches/7': FakeReply(_branch(7, 3)),
      'GET /branches': FakeReply({
        'branches': [_branch(7, 3), _branch(8, 3), _branch(9, 4)],
        'total': 3,
      }),
    });
    final offers = await ApiClinicRepository(api.dio()).clinicOffers('7');
    expect([for (final o in offers) o.clinicId], ['7', '8']);
  });
}
