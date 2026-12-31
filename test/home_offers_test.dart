import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:urclinic_patient_app/data/mock/mock_data.dart';
import 'package:urclinic_patient_app/data/models/advert.dart';
import 'package:urclinic_patient_app/data/repositories/appointment_repository.dart';
import 'package:urclinic_patient_app/data/repositories/clinic_repository.dart';
import 'package:urclinic_patient_app/data/repositories/home_repository.dart';
import 'package:urclinic_patient_app/features/home/cubit/home_cubit.dart';
import 'package:urclinic_patient_app/features/offers/cubit/offers_cubit.dart';

/// Returns the demo clinics so the counts below stay checkable.
class _FakeHomeRepository extends HomeRepository {
  _FakeHomeRepository() : super(Dio());

  @override
  Future<HomeRemote> fetchHome([HomeQuery query = const HomeQuery()]) async => (
    adverts: const <Advert>[],
    offers: MockData.homeFeed.offers,
    clinics: MockData.homeFeed.clinics,
    total: MockData.homeFeed.clinics.length,
  );

  @override
  Future<int> count(HomeQuery query) async => query.filter.emergency ? 2 : 5;
}

/// Counts must match the numbers printed in the demo.
void main() {
  final repo = MockClinicRepository();

  test('B3: "عرض النتائج (٥)" empty, "(٢)" emergency + discounts', () async {
    final cubit = HomeCubit(
      repo,
      _FakeHomeRepository(),
      MockAppointmentRepository(),
    );
    await cubit.load();
    expect(await cubit.countFor(const HomeFilter()), 5);
    expect(
      await cubit.countFor(const HomeFilter(emergency: true, discounts: true)),
      2,
    );
    expect(const HomeFilter(emergency: true, discounts: true).activeCount, 2);
  });

  test('B5: any value of a group, every chosen group', () async {
    final cubit = OffersCubit(repo);
    await pumpEventQueue();
    const braces = FilterChoice('تقويم الأسنان');
    const cleaning = FilterChoice('تنظيف الأسنان');
    expect(await cubit.countFor(const OffersFilter()), 5);
    expect(await cubit.countFor(OffersFilter(specialties: {braces})), 1);
    expect(
      await cubit.countFor(
        OffersFilter(specialties: {braces}, services: {cleaning}),
      ),
      0,
    );
  });

  test(
    'B4-Offers-FromClinic: only the offers of that clinic, "فلتر (١)"',
    () async {
      final cubit = OffersCubit(repo, clinicId: 'c1');
      await pumpEventQueue();
      expect(cubit.state.offers.length, 2);
      expect(cubit.state.filter.count, 1);
      await cubit.removeValue(cubit.state.filter.values.single);
      expect(cubit.state.offers.length, 5); // back to all offers (B4-Offers)
    },
  );
}
