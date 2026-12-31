import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/models/home_feed.dart';
import '../../../data/repositories/clinic_repository.dart';

enum SearchStatus { loading, ready, failure }

class SearchState extends Equatable {
  const SearchState({
    this.query = '',
    this.filter = const SearchFilter(),
    this.type,
    this.results = const [],
    this.total = 0,
    this.page = 1,
    this.options,
    this.status = SearchStatus.loading,
    this.offline = false,
    this.refreshing = false,
    this.loadingMore = false,
  });

  final String query;
  final SearchFilter filter;

  /// Only this kind of result: set after tapping a speciality or service of
  /// several branches, until the text or the filter changes.
  final SearchResultType? type;

  /// The pages loaded so far.
  final List<SearchResult> results;

  /// The matches of every page.
  final int total;
  final int page;
  final SearchFilterOptions? options;
  final SearchStatus status;

  /// The load failed for lack of internet (vs. an unknown error).
  final bool offline;

  /// New results are on their way; [results] are still the old ones.
  final bool refreshing;
  final bool loadingMore;

  /// C1-BeforeTyping: nothing typed and no filter.
  bool get isIdle => query.trim().isEmpty && filter.isEmpty;

  bool get hasMore => results.length < total;

  SearchState copyWith({
    String? query,
    SearchFilter? filter,
    SearchResultType? Function()? type,
    List<SearchResult>? results,
    int? total,
    int? page,
    SearchFilterOptions? options,
    SearchStatus? status,
    bool? offline,
    bool? refreshing,
    bool? loadingMore,
  }) => SearchState(
    query: query ?? this.query,
    filter: filter ?? this.filter,
    type: type != null ? type() : this.type,
    results: results ?? this.results,
    total: total ?? this.total,
    page: page ?? this.page,
    options: options ?? this.options,
    status: status ?? this.status,
    offline: offline ?? this.offline,
    refreshing: refreshing ?? this.refreshing,
    loadingMore: loadingMore ?? this.loadingMore,
  );

  @override
  List<Object?> get props => [
    query,
    filter,
    type,
    results,
    total,
    page,
    options,
    status,
    offline,
    refreshing,
    loadingMore,
  ];
}

/// C1 search + C2 filter. The server matches and filters.
class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._repo, {String query = '', SearchFilter? filter})
    : super(SearchState(query: query, filter: filter ?? const SearchFilter())) {
    load();
  }

  final ClinicRepository _repo;

  /// The pause in typing before the server is asked.
  static const typingPause = Duration(milliseconds: 400);

  /// An answer to an older text or filter is dropped.
  int _request = 0;

  /// The first load, and the retry after a failure.
  Future<void> load() async {
    emit(state.copyWith(status: SearchStatus.loading, offline: false));
    try {
      final options = await _repo.searchFilterOptions();
      if (isClosed) return;
      emit(state.copyWith(options: options));
      await _fetch();
    } catch (e, s) {
      _fail(e, s);
    }
  }

  Future<void> _fetch() async {
    final request = ++_request;
    if (state.isIdle) {
      emit(
        state.copyWith(
          results: const [],
          total: 0,
          page: 1,
          status: SearchStatus.ready,
          refreshing: false,
          loadingMore: false,
        ),
      );
      return;
    }
    emit(state.copyWith(refreshing: true, loadingMore: false));
    try {
      final result = await _repo.search(
        state.query,
        state.filter,
        type: state.type,
      );
      if (isClosed || request != _request) return;
      emit(
        state.copyWith(
          results: result.items,
          total: result.total,
          page: 1,
          status: SearchStatus.ready,
          refreshing: false,
        ),
      );
    } catch (e, s) {
      if (request == _request) _fail(e, s);
    }
  }

  void _fail(Object e, StackTrace s) {
    // Not addError(): in debug Bloc rethrows it as an uncaught error.
    developer.log('Search failed', error: e, stackTrace: s);
    if (isClosed) return;
    emit(
      state.copyWith(
        status: SearchStatus.failure,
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
      final result = await _repo.search(
        state.query,
        state.filter,
        type: state.type,
        page: page,
      );
      if (isClosed || request != _request) return;
      emit(
        state.copyWith(
          results: [...state.results, ...result.items],
          // An empty page ends the list whatever the old total said.
          total: result.items.isEmpty ? state.results.length : result.total,
          page: page,
          loadingMore: false,
        ),
      );
    } catch (e, s) {
      // The pages shown stay; scrolling again retries.
      developer.log('Search page failed', error: e, stackTrace: s);
      if (isClosed || request != _request) return;
      emit(state.copyWith(loadingMore: false));
    }
  }

  Future<void> setQuery(String q) async {
    if (q == state.query) return;
    final request = ++_request;
    emit(state.copyWith(query: q, type: () => null, refreshing: true));
    if (!state.isIdle) await Future<void>.delayed(typingPause);
    if (isClosed || request != _request) return;
    await _fetch();
  }

  Future<void> applyFilter(SearchFilter f) async {
    emit(state.copyWith(filter: f, type: () => null));
    await _fetch();
  }

  /// Lists the clinics of a speciality or service found in several branches.
  Future<void> showClinics(SearchResult r) async {
    final choice = r.choice!;
    emit(
      state.copyWith(
        query: '',
        filter: r.type == SearchResultType.service
            ? state.filter.copyWith(services: {choice})
            : state.filter.copyWith(specialties: {choice}),
        type: () => SearchResultType.clinic,
      ),
    );
    await _fetch();
  }

  /// Removes one chip (C1-Chips "إزالة …").
  Future<void> removeChip(SearchChip chip) {
    final f = state.filter;
    Set<FilterChoice> without(SearchChipKind kind, Set<FilterChoice> set) =>
        chip.kind == kind
        ? {
            for (final c in set)
              if (c.name != chip.value) c,
          }
        : set;
    return applyFilter(
      SearchFilter(
        specialties: without(SearchChipKind.specialty, f.specialties),
        clinics: without(SearchChipKind.clinic, f.clinics),
        services: without(SearchChipKind.service, f.services),
        insurers: without(SearchChipKind.insurer, f.insurers),
        anyInsurance:
            f.anyInsurance && chip.kind != SearchChipKind.anyInsurance,
        gender: chip.kind == SearchChipKind.gender ? null : f.gender,
        emergency: f.emergency && chip.kind != SearchChipKind.emergency,
        discounts: f.discounts && chip.kind != SearchChipKind.discounts,
      ),
    );
  }

  /// "عرض النتائج (n)" for a filter not applied yet.
  Future<int> countFor(SearchFilter f) async =>
      (await _repo.search(state.query, f)).total;

  /// Chips shown above the results, in the demo order. Labels are resolved
  /// in the view so they follow the app language.
  List<SearchChip> get chips {
    final f = state.filter;
    return [
      for (final v in f.specialties)
        SearchChip(SearchChipKind.specialty, v.name),
      for (final v in f.clinics) SearchChip(SearchChipKind.clinic, v.name),
      for (final v in f.services) SearchChip(SearchChipKind.service, v.name),
      for (final v in f.insurers) SearchChip(SearchChipKind.insurer, v.name),
      if (f.anyInsurance) const SearchChip(SearchChipKind.anyInsurance),
      if (f.gender != null) SearchChip(SearchChipKind.gender, f.gender!.name),
      if (f.emergency) const SearchChip(SearchChipKind.emergency),
      if (f.discounts) const SearchChip(SearchChipKind.discounts),
    ];
  }
}

enum SearchChipKind {
  specialty,
  clinic,
  service,
  insurer,
  anyInsurance,
  gender,
  emergency,
  discounts,
}

/// One removable chip. [value] is the data value (name, or gender name).
class SearchChip extends Equatable {
  const SearchChip(this.kind, [this.value]);

  final SearchChipKind kind;
  final String? value;

  @override
  List<Object?> get props => [kind, value];
}
