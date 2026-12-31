import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/mock/mock_data.dart';
import 'package:urclinic_patient_app/data/models/booking.dart';
import 'package:urclinic_patient_app/data/models/offer.dart';
import 'package:urclinic_patient_app/data/repositories/appointment_repository.dart';
import 'package:urclinic_patient_app/data/utils/branch_mapper.dart';
import 'package:urclinic_patient_app/features/booking/cubit/booking_calendar.dart';
import 'package:urclinic_patient_app/features/booking/cubit/booking_summary_cubit.dart';

/// Refuses the offer, takes a usual booking.
class _Repo extends MockAppointmentRepository {
  final sent = <BookingRequest>[];

  @override
  Future<int> book(BookingRequest request) async {
    sent.add(request);
    if (request.offerId == null) return 7;
    final options = RequestOptions(path: '/appointments');
    throw DioException(
      requestOptions: options,
      response: Response(
        requestOptions: options,
        statusCode: 409,
        data: {'message': 'offer_unavailable'},
      ),
    );
  }
}

void main() {
  test('offer title: the department, else the clinic words', () {
    final offers = BranchMapper.offers({
      'id': 1,
      'clinicName': {'ar': 'عيادة', 'en': 'Clinic'},
      'profile': {
        'departments': [
          {
            'id': 3,
            'name': {'ar': 'تقويم', 'en': 'Braces'},
            'services': <Object>[],
          },
        ],
      },
      'offers': [
        {'id': 1, 'discount': 20, 'to': '2099-01-01', 'specialityId': 3},
        {'id': 2, 'discount': 15, 'to': '2099-01-01', 'text': 'فحص شامل'},
      ],
    }, 'ar');
    expect([for (final o in offers) o.title], ['تقويم', 'فحص شامل']);
    expect(offers.first.specialityId, '3');
  });

  test('only the days of the offer can be chosen', () {
    final calendar = BookingCalendar(
      now: DateTime(2027, 1, 1),
      schedule: null,
      from: DateTime(2027, 1, 1),
      until: DateTime(2027, 1, 3),
    );
    expect(calendar.dayOf(DateTime(2027, 1, 3))!.isSelectable, isTrue);
    expect(calendar.dayOf(DateTime(2027, 1, 4))!.isSelectable, isFalse);
  });

  test('a refused offer can be booked without it, with a new key', () async {
    final repo = _Repo();
    final cubit = BookingSummaryCubit(
      repo,
      BookingDraft(
        doctor: MockData.doctor1,
        clinic: MockData.clinic1,
        department: 'تقويم',
        dateTime: DateTime(2027, 1, 2, 9),
        patientName: 'x',
        offer: Offer(
          id: '5',
          discount: 20,
          title: 'تقويم',
          clinicId: '1',
          clinicLabel: 'عيادة',
          endDate: DateTime(2099),
        ),
      ),
    );
    await cubit.confirm();
    expect(cubit.state.offerRejected, isTrue);

    await cubit.confirmWithoutOffer();
    expect(cubit.state.status, BookingSummaryStatus.success);
    expect([for (final r in repo.sent) r.offerId], ['5', null]);
    expect(repo.sent[0].idempotencyKey, isNot(repo.sent[1].idempotencyKey));
  });
}
