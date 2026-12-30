import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/repositories/api_clinic_repository.dart';
import 'package:urclinic_patient_app/features/map/cubit/map_cubit.dart';

import 'support/fake_api.dart';

Future<void> settle() async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

final _api = FakeApi({
  'GET /map': const FakeReply([
    {
      'id': 7,
      'clinicName': {'ar': 'عيادة', 'en': 'Clinic'},
      'branchName': {'ar': 'فرع السالمية', 'en': 'Salmiya Branch'},
      'areaId': 3,
      'mapsUrl': 'https://maps.example/a',
      'coordinates': {'latitude': 29.33, 'longitude': 48.07},
    },
    {
      'id': 8,
      'clinicName': {'ar': 'مركز', 'en': 'Center'},
      'branchName': {'ar': '', 'en': ''},
      'areaId': 3,
      'mapsUrl': 'https://maps.app.goo.gl/short',
      'coordinates': null,
    },
  ]),
  'GET /areas': const FakeReply([
    {
      'id': 1,
      'name': {'ar': 'حولي', 'en': 'Hawalli'},
      'areas': [
        {
          'id': 3,
          'name': {'ar': 'السالمية', 'en': 'Salmiya'},
        },
      ],
    },
  ]),
});

void main() {
  test('GET /map: names, area, link and the place of each branch', () async {
    final repo = ApiClinicRepository(_api.dio());
    final list = await repo.mapBranches('ar');
    expect(list.map((b) => b.label), ['عيادة – فرع السالمية', 'مركز']);
    expect(list.first.area, 'السالمية');
    expect(list.first.latitude, 29.33);
    expect(list.first.mapsUrl, 'https://maps.example/a');
    // A shortened link has no coordinates: no pin, but the link is kept.
    expect(list.last.hasLocation, isFalse);
    expect(list.last.mapsUrl, 'https://maps.app.goo.gl/short');

    final en = await repo.mapBranches('en');
    expect(en.first.label, 'Clinic – Salmiya Branch');
    expect(en.first.area, 'Salmiya');
  });

  test('the map shows only the branches that have a place', () async {
    final c = MapCubit(ApiClinicRepository(_api.dio()), lang: 'ar');
    await settle();
    expect(c.state.status, MapStatus.ready);
    expect(c.state.branches.map((b) => b.id), ['7']);

    c.select(c.state.branches.first);
    expect(c.state.selected?.id, '7');
    c.select(c.state.branches.first);
    expect(c.state.selected, isNull);
  });
}
