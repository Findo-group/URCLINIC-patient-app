import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/models/home_feed.dart';
import 'package:urclinic_patient_app/data/repositories/api_clinic_repository.dart';
import 'package:urclinic_patient_app/features/search/cubit/search_cubit.dart';

import 'support/fake_api.dart';

Map<String, String> _text(String v) => {'ar': v, 'en': v};

FakeApi _api() => FakeApi({
  'GET /search/filters': FakeReply({
    'branches': [
      {
        'id': 7,
        'clinicId': 3,
        'clinicName': _text('عيادة'),
        'name': _text('أ'),
      },
    ],
    'specialities': [
      {
        'ids': [4],
        'name': _text('تقويم'),
      },
    ],
    'services': <Object>[],
  }),
  'GET /insurance-companies': const FakeReply(<Object>[]),
  'GET /search': FakeReply({
    'results': [
      {
        'type': 'speciality',
        'ids': [4],
        'name': _text('تقويم'),
        'branchIds': [7],
      },
      {
        'type': 'service',
        'ids': [9, 10],
        'name': _text('تنظيف'),
        'specialityIds': [4, 5],
        'branchIds': [7, 8],
      },
    ],
    'total': 2,
  }),
});

void main() {
  test('nothing typed asks for no results', () async {
    final api = _api();
    final c = SearchCubit(ApiClinicRepository(api.dio()));
    await pumpEventQueue();
    expect(c.state.isIdle, isTrue);
    expect(api.to('GET /search'), isEmpty);
  });

  test('typing sends one request, after the pause', () async {
    final api = _api();
    final c = SearchCubit(ApiClinicRepository(api.dio()));
    await pumpEventQueue();
    final first = c.setQuery('تق');
    await c.setQuery('تقويم');
    await first;
    expect(api.to('GET /search').single.queryParameters, {
      'q': 'تقويم',
      'page': 1,
    });
    final one = c.state.results.first;
    expect([one.clinicId, one.departmentId], ['7', '4']);
    expect(c.state.results.last.branchCount, 2);
  });

  test('several branches: tapping lists their clinics', () async {
    final api = _api();
    final c = SearchCubit(ApiClinicRepository(api.dio()), query: 'تن');
    await pumpEventQueue();
    await c.showClinics(c.state.results.last);
    expect(api.to('GET /search').last.queryParameters, {
      'serviceId': '9,10',
      'type': 'clinic',
      'page': 1,
    });
    expect(c.chips.single.value, 'تنظيف');
  });

  test('the filter goes to the server', () async {
    final api = _api();
    final repo = ApiClinicRepository(api.dio());
    await repo.search(
      '',
      SearchFilter(
        clinics: {
          const FilterChoice('عيادة', [3]),
        },
        anyInsurance: true,
        gender: DoctorGender.female,
        emergency: true,
        discounts: true,
      ),
    );
    expect(api.to('GET /search').single.queryParameters, {
      'clinicId': '3',
      'hasInsurance': 1,
      'gender': 'female',
      'emergency': 1,
      'hasOffers': 1,
      'page': 1,
    });
  });
}
