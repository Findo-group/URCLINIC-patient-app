import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../core/utils/idempotency_key.dart';
import '../../../data/models/booking.dart';
import '../../../data/repositories/appointment_repository.dart';

enum BookingSummaryStatus {
  idle,
  submitting,

  /// Booked: [BookingSummaryState.number] is the appointment number.
  success,

  /// Failed: [BookingSummaryState.failure] says why.
  failure,
}

class BookingSummaryState extends Equatable {
  const BookingSummaryState({
    this.status = BookingSummaryStatus.idle,
    this.number,
    this.failure,
    this.withOffer = false,
  });

  /// The booking is still sent with its offer.
  final bool withOffer;

  final BookingSummaryStatus status;
  final int? number;
  final Failure? failure;

  bool get isSubmitting => status == BookingSummaryStatus.submitting;

  /// Someone else took the time: the form must show the times again.
  bool get slotTaken => failure?.code == 'slot_taken';

  /// The offer cannot be used: "احجز بدون عرض" is offered.
  bool get offerRejected =>
      withOffer &&
      (failure?.code == 'offer_unavailable' ||
          failure?.code == 'offer_not_found' ||
          (failure?.fieldErrors.containsKey('offerId') ?? false));

  @override
  List<Object?> get props => [status, number, failure, withOffer];
}

/// E4 summary: "تأكيد الحجز" sends the booking once.
class BookingSummaryCubit extends Cubit<BookingSummaryState> {
  BookingSummaryCubit(this._repo, this._draft, {String? idempotencyKey})
    : _key = idempotencyKey ?? newIdempotencyKey(),
      _offerId = _draft.offer?.id,
      super(BookingSummaryState(withOffer: _draft.offer != null));

  final AppointmentRepository _repo;
  final BookingDraft _draft;

  /// One key per summary screen: tapping "تأكيد الحجز" again after a failure
  /// sends the same booking with the same key, so it can never be booked
  /// twice. A different time or patient opens a new summary, with a new key.
  String _key;
  String? _offerId;

  /// The same booking as a usual one. A different request needs a new key.
  Future<void> confirmWithoutOffer() async {
    if (state.isSubmitting) return;
    _offerId = null;
    _key = newIdempotencyKey();
    await confirm();
  }

  Future<void> confirm() async {
    if (state.isSubmitting || state.status == BookingSummaryStatus.success) {
      return;
    }
    final withOffer = _offerId != null;
    emit(
      BookingSummaryState(
        status: BookingSummaryStatus.submitting,
        withOffer: withOffer,
      ),
    );
    try {
      final number = await _repo.book(
        BookingRequest(
          clinicId: _draft.clinic.id,
          doctorId: _draft.doctor.id,
          departmentId: _draft.departmentId,
          dependantId: _draft.dependant?.id,
          dateTime: _draft.dateTime,
          note: _draft.medicalHistory.isEmpty ? null : _draft.medicalHistory,
          reportIds: _draft.reportIds,
          offerId: _offerId,
          idempotencyKey: _key,
        ),
      );
      if (isClosed) return;
      emit(
        BookingSummaryState(
          status: BookingSummaryStatus.success,
          number: number,
          withOffer: withOffer,
        ),
      );
    } catch (e, s) {
      developer.log('Booking failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(
        BookingSummaryState(
          status: BookingSummaryStatus.failure,
          withOffer: withOffer,
          failure: e is DioException
              ? Failure.fromDio(e)
              : const Failure(code: 'unknown'),
        ),
      );
    }
  }
}
