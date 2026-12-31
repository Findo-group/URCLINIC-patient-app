import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/filter_options.dart';
import '../../../data/models/offer.dart';
import '../../../data/models/offers_filter.dart';
import '../../../data/repositories/clinic_repository.dart';

export '../../../data/models/filter_options.dart';
export '../../../data/models/offers_filter.dart';

enum OffersStatus { loading, ready, failure }

class OffersState extends Equatable {
  const OffersState({
    this.offers = const [],
    this.total = 0,
    this.page = 1,
    this.filter = const OffersFilter(),
    this.sort = OffersSort.soonest,
    this.options = const FilterOptions(),
    this.status = OffersStatus.loading,
    this.offline = false,
    this.refreshing = false,
    this.loadingMore = false,
  });

  /// The pages loaded so far, in the server's order.
  final List<Offer> offers;

  /// The matches of every page.
  final int total;
  final int page;
  final OffersFilter filter;
  final OffersSort sort;
  final FilterOptions options;
  final OffersStatus status;

  /// The load failed for lack of internet (vs. an unknown error).
  final bool offline;

  /// A new filter or sort is on its way; [offers] are still the old ones.
  final bool refreshing;
  final bool loadingMore;

  bool get hasMore => offers.length < total;

  OffersState copyWith({
    List<Offer>? offers,
    int? total,
    int? page,
    OffersFilter? filter,
    OffersSort? sort,
    FilterOptions? options,
    OffersStatus? status,
    bool? offline,
    bool? refreshing,
    bool? loadingMore,
  }) => OffersState(
    offers: offers ?? this.offers,
    total: total ?? this.total,
    page: page ?? this.page,
    filter: filter ?? this.filter,
    sort: sort ?? this.sort,
    options: options ?? this.options,
    status: status ?? this.status,
    offline: offline ?? this.offline,
    refreshing: refreshing ?? this.refreshing,
    loadingMore: loadingMore ?? this.loadingMore,
  );

  @override
  List<Object?> get props => [
    offers,
    total,
    page,
    filter,
    sort,
    options,
    status,
    offline,
    refreshing,
    loadingMore,
  ];
}

/// B4-Offers / B4-Offers-FromClinic (+ B5 filter, B6 sort). The server does
/// the filtering and the sorting.
class OffersCubit extends Cubit<OffersState> {
  OffersCubit(this._repo, {this.clinicId}) : super(const OffersState()) {
    load();
  }

  final ClinicRepository _repo;

  /// The branch whose clinic page opened the list: it starts filtered by
  /// that clinic.
  final String? clinicId;

  /// An answer to an older filter or sort is dropped.
  int _request = 0;

  /// The first load, and the retry after a failure.
  Future<void> load() async {
    emit(state.copyWith(status: OffersStatus.loading, offline: false));
    try {
      final options = await _repo.offerFilterOptions();
      var filter = state.filter;
      final branch = clinicId;
      if (branch != null && filter.isEmpty) {
        filter = OffersFilter(clinics: {await _repo.clinicChoice(branch)});
      }
      if (isClosed) return;
      emit(state.copyWith(options: options, filter: filter));
      await _fetch();
    } catch (e, s) {
      _fail(e, s);
    }
  }

  Future<void> _fetch() async {
    final request = ++_request;
    emit(state.copyWith(refreshing: true, loadingMore: false));
    try {
      final result = await _repo.offers(filter: state.filter, sort: state.sort);
      if (isClosed || request != _request) return;
      emit(
        state.copyWith(
          offers: result.items,
          total: result.total,
          page: 1,
          status: OffersStatus.ready,
          refreshing: false,
        ),
      );
    } catch (e, s) {
      if (request == _request) _fail(e, s);
    }
  }

  void _fail(Object e, StackTrace s) {
    // Not addError(): in debug Bloc rethrows it as an uncaught error.
    developer.log('Offers load failed', error: e, stackTrace: s);
    if (isClosed) return;
    emit(
      state.copyWith(
        status: OffersStatus.failure,
        offline: isNetworkError(e),
        refreshing: false,
      ),
    );
  }

  Future<void> loadMore() async {
    if (state.loadingMore || state.refreshing || !state.hasMore) return;
    final request = _request;
    final page = state.page + 1;
    emit(state.copyWith(loadingMore: true));
    try {
      final result = await _repo.offers(
        filter: state.filter,
        sort: state.sort,
        page: page,
      );
      if (isClosed || request != _request) return;
      emit(
        state.copyWith(
          offers: [...state.offers, ...result.items],
          // An empty page ends the list whatever the old total said.
          total: result.items.isEmpty ? state.offers.length : result.total,
          page: page,
          loadingMore: false,
        ),
      );
    } catch (e, s) {
      // The pages shown stay; scrolling again retries.
      developer.log('Offers page failed', error: e, stackTrace: s);
      if (isClosed || request != _request) return;
      emit(state.copyWith(loadingMore: false));
    }
  }

  /// "عرض النتائج (n)" for a choice not applied yet.
  Future<int> countFor(OffersFilter f) async =>
      (await _repo.offers(filter: f)).total;

  Future<void> applyFilter(OffersFilter f) async {
    emit(state.copyWith(filter: f));
    await _fetch();
  }

  Future<void> removeValue(FilterChoice v) =>
      applyFilter(state.filter.without(v));

  Future<void> setSort(OffersSort s) async {
    emit(state.copyWith(sort: s));
    await _fetch();
  }
}
