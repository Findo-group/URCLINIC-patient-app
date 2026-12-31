import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/datasources/location_source.dart';
import 'package:urclinic_patient_app/data/models/geo_point.dart';
import 'package:urclinic_patient_app/data/repositories/appointment_repository.dart';
import 'package:urclinic_patient_app/data/repositories/clinic_repository.dart';
import 'package:urclinic_patient_app/data/repositories/home_repository.dart';
import 'package:urclinic_patient_app/features/home/cubit/home_cubit.dart';

import 'support/fake_api.dart';

class _Here implements LocationSource {
  _Here([this.issue]);

  final LocationIssue? issue;

  @override
  Future<GeoPoint> current() async {
    if (issue != null) throw LocationException(issue!);
    return const GeoPoint(29.3, 47.9);
  }
}

HomeCubit _cubit(FakeApi api, LocationSource location) => HomeCubit(
  MockClinicRepository(),
  HomeRepository(api.dio()),
  MockAppointmentRepository(),
  location: location,
  autoLoad: false,
);

void main() {
  test('nearest: the order comes from the server for this place', () async {
    final api = FakeApi({
      'GET /branches': const FakeReply({
        'branches': [
          {'id': 2, 'clinicName': <String, String>{}},
          {'id': 1, 'clinicName': <String, String>{}},
        ],
        'total': 2,
      }),
    });
    final cubit = _cubit(api, _Here());
    await cubit.setSort(HomeSort.nearest);
    expect(cubit.state.sort, HomeSort.nearest);
    expect(cubit.state.total, 2);
    expect(api.calls.single.queryParameters, {
      'sort': 'nearest',
      'lat': 29.3,
      'lng': 47.9,
      'page': 1,
    });
  });

  test('nearest refused: the sort stays and the reason is kept', () async {
    final api = FakeApi({});
    final cubit = _cubit(api, _Here(LocationIssue.denied));
    await cubit.setSort(HomeSort.nearest);
    expect(cubit.state.sort, HomeSort.az);
    expect(cubit.state.locationIssue, LocationIssue.denied);
    expect(cubit.state.sortFailures, 1);
    expect(api.calls, isEmpty);
  });

  test('a filter and a sort go to the server together', () async {
    final api = FakeApi({
      'GET /branches': const FakeReply({'branches': <Object>[], 'total': 0}),
    });
    final cubit = _cubit(api, _Here());
    await cubit.applyFilter(
      const HomeFilter(emergency: true, discounts: true, insurerIds: {1, 2}),
    );
    await cubit.setSort(HomeSort.za);
    expect(api.calls.last.queryParameters, {
      'emergency': 1,
      'hasOffers': 1,
      'insuranceId': '1,2',
      'sort': 'name_desc',
      'page': 1,
    });
  });

  test('a failed filter keeps the one shown', () async {
    final cubit = _cubit(FakeApi({}), _Here());
    await cubit.applyFilter(const HomeFilter(emergency: true));
    expect(cubit.state.filter, const HomeFilter());
    expect(cubit.state.sortFailures, 1);
  });
}
