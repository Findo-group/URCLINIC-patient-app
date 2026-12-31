import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/models/filter_options.dart';
import 'package:urclinic_patient_app/data/models/offers_filter.dart';
import 'package:urclinic_patient_app/data/repositories/api_clinic_repository.dart';

import 'support/fake_api.dart';

Map<String, String> _text(String v) => {'ar': v, 'en': v};

Map<String, dynamic> _branch(int id, int clinicId) => {
  'id': id,
  'clinicId': clinicId,
  'clinicName': _text('عيادة'),
  'name': _text('فرع $id'),
};

void main() {
  final api = FakeApi({
    'GET /offers/filters': FakeReply({
      'branches': [_branch(7, 3), _branch(8, 3)],
      'specialities': [
        {
          'ids': [4, 5],
          'name': _text('تقويم'),
        },
      ],
      'services': [
        {
          'ids': [9],
          'name': _text('تنظيف'),
        },
      ],
    }),
    'GET /offers': const FakeReply({
      'offers': [
        {
          'id': 1,
          'branchId': 8,
          'specialityId': 5,
          'discount': 20,
          'serviceIds': [9],
          'to': '2099-01-01',
        },
      ],
      'total': 21,
    }),
  });
  final repo = ApiClinicRepository(api.dio());

  test('one clinic choice for all its branches', () async {
    final options = await repo.offerFilterOptions();
    expect(options.clinics, const [
      FilterChoice('عيادة', [3]),
    ]);
  });

  test('the filter goes to the server, the names come back', () async {
    final page = await repo.offers(
      filter: OffersFilter(
        specialties: {
          FilterChoice('تقويم', [4, 5]),
        },
      ),
      sort: OffersSort.highest,
    );
    expect(api.to('GET /offers').last.queryParameters, {
      'specialityId': '4,5',
      'sort': 'highest',
      'page': 1,
    });
    expect(page.total, 21);
    expect(page.items.single.clinicLabel, 'عيادة – فرع 8');
    expect(page.items.single.title, 'تقويم');
    expect(page.items.single.services, ['تنظيف']);
  });
}
