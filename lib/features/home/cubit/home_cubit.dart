import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../data/datasources/location_source.dart';
import '../../../data/models/geo_point.dart';
import '../../../data/models/appointment.dart';
import '../../../data/models/clinic.dart';
import '../../../data/models/home_feed.dart';
import '../../../data/models/home_query.dart';
import '../../../data/models/insurance_company.dart';
import '../../../data/repositories/notification_repository.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../../../data/repositories/home_repository.dart';

export '../../../data/models/home_query.dart';

enum HomeStatus { loading, ready, failure }

class HomeState extends Equatable {
  const HomeState({
    this.feed,
    this.filter = const HomeFilter(),
    this.sort = HomeSort.az,
    this.insuranceCompanies = const [],
    this.status = HomeStatus.loading,
    this.offline = false,
    this.total = 0,
    this.page = 1,
    this.place,
    this.refreshing = false,
    this.loadingMore = false,
    this.locationIssue,
    this.sortFailures = 0,
  });

  /// The clinics of every page of the list.
  final int total;
  final int page;

  /// The place the list is sorted from, for [HomeSort.nearest].
  final GeoPoint? place;

  /// A new filter or sort is on its way; [clinics] are still the old ones.
  final bool refreshing;
  final bool loadingMore;

  /// Why the last filter or sort failed; null for a network error.
  final LocationIssue? locationIssue;

  /// Grows on each failed filter or sort.
  final int sortFailures;

  final HomeFeed? feed;
  final HomeStatus status;

  /// Options of "يقبل التأمين" in the filter.
  final List<InsuranceCompany> insuranceCompanies;

  /// The load failed because there is no internet connection (vs. an
  /// unknown error). Only meaningful when [status] is [HomeStatus.failure].
  final bool offline;

  final HomeFilter filter;
  final HomeSort sort;

  /// "العيادات": the pages loaded so far, in the server's order.
  List<Clinic> get clinics => feed?.clinics ?? const [];

  bool get hasMore => clinics.length < total;

  HomeState copyWith({
    HomeFeed? feed,
    HomeFilter? filter,
    HomeSort? sort,
    List<InsuranceCompany>? insuranceCompanies,
    HomeStatus? status,
    bool? offline,
    int? total,
    int? page,
    GeoPoint? place,
    bool? refreshing,
    bool? loadingMore,
  }) => HomeState(
    feed: feed ?? this.feed,
    filter: filter ?? this.filter,
    sort: sort ?? this.sort,
    insuranceCompanies: insuranceCompanies ?? this.insuranceCompanies,
    status: status ?? this.status,
    offline: offline ?? this.offline,
    total: total ?? this.total,
    page: page ?? this.page,
    place: place ?? this.place,
    refreshing: refreshing ?? this.refreshing,
    loadingMore: loadingMore ?? this.loadingMore,
    locationIssue: locationIssue,
    sortFailures: sortFailures,
  );

  /// The list stays as it was; the view says why.
  HomeState listFailed(LocationIssue? issue) => HomeState(
    feed: feed,
    filter: filter,
    sort: sort,
    insuranceCompanies: insuranceCompanies,
    status: status,
    offline: offline,
    total: total,
    page: page,
    place: place,
    locationIssue: issue,
    sortFailures: sortFailures + 1,
  );

  @override
  List<Object?> get props => [
    feed,
    filter,
    sort,
    insuranceCompanies,
    status,
    offline,
    total,
    page,
    place,
    refreshing,
    loadingMore,
    locationIssue,
    sortFailures,
  ];
}

/// B1 home + B2 sort + B3 filter.
///
/// The home is all or nothing: it stays in [HomeStatus.loading] until every
/// request it needs has finished, then it is either ready or a failure.
class HomeCubit extends Cubit<HomeState> {
  /// [autoLoad] false at app level: the splash starts the load after sign-in.
  HomeCubit(
    this._clinics,
    this._adverts,
    this._appointments, {
    this._notifications,
    this._location,
    bool autoLoad = true,
  }) : super(const HomeState()) {
    if (autoLoad) load();
  }

  final ClinicRepository _clinics;
  final HomeRepository _adverts;
  final AppointmentRepository _appointments;
  final NotificationRepository? _notifications;
  final LocationSource? _location;

  /// The filter and sort last asked for; [state] takes them once the server
  /// answered.
  HomeFilter _filter = const HomeFilter();
  HomeSort _sort = HomeSort.az;

  /// Only the last asked list is shown, however long it takes.
  int _listRequest = 0;

  HomeQuery get _shownQuery =>
      HomeQuery(filter: state.filter, sort: state.sort, place: state.place);

  /// Loads everything the screen shows. The first load (and a retry after a
  /// failure) shows the skeleton; a refresh keeps the current content and a
  /// failed refresh leaves it untouched.
  Future<void> load() async {
    final hasContent = state.feed != null;
    if (!hasContent) {
      emit(state.copyWith(status: HomeStatus.loading, offline: false));
    }

    try {
      final base = await _clinics.homeFeed();
      // Both run together. GET /branches is required: its error is the
      // one reported. The next appointment never throws (see below).
      final nextFuture = _nextAppointment();
      final insurersFuture = _insuranceCompanies();
      final unreadFuture = _hasUnread();
      // This list replaces whatever was on its way; a filter or sort still
      // waited for is asked again below.
      final request = ++_listRequest;
      emit(state.copyWith(loadingMore: false));
      final remote = await _adverts.fetchHome(_shownQuery);
      final next = await nextFuture;
      final insurers = await insurersFuture;
      final unread = await unreadFuture;
      if (isClosed) return;
      // A filter or sort picked meanwhile keeps its own list.
      final current = request == _listRequest;

      emit(
        state.copyWith(
          total: current ? remote.total : null,
          page: current ? 1 : null,
          feed: _withRemote(
            state.feed ?? base,
            remote,
            next,
            clinics: current ? null : state.clinics,
          ).withUnread(unread ?? state.feed?.hasUnreadNotifications ?? false),
          insuranceCompanies: insurers,
          status: HomeStatus.ready,
        ),
      );
    } catch (e, s) {
      // Not addError(): in debug Bloc rethrows it as an uncaught error.
      developer.log('Home load failed', error: e, stackTrace: s);
      if (isClosed) return;
      if (!hasContent) {
        emit(
          state.copyWith(
            status: HomeStatus.failure,
            offline: isNetworkError(e),
          ),
        );
      }
    }
    if (!isClosed && state.refreshing) await _refreshList();
  }

  /// The bell's dot, or null when it could not be asked.
  Future<bool?> _hasUnread() async {
    try {
      final count = await _notifications?.unreadCount();
      return count == null ? null : count > 0;
    } catch (e, s) {
      developer.log('Unread count failed', error: e, stackTrace: s);
      return null;
    }
  }

  /// Updates the dot only, e.g. when coming back from the notifications.
  Future<void> refreshUnread() async {
    final unread = await _hasUnread();
    final feed = state.feed;
    if (isClosed || unread == null || feed == null) return;
    emit(state.copyWith(feed: feed.withUnread(unread)));
  }

  /// The next upcoming appointment, or null when there is none or it could
  /// not be loaded: only its card is hidden, the home still shows.
  Future<Appointment?> _nextAppointment() async {
    try {
      final items = await _appointments.list(AppointmentsTab.upcoming);
      return items.firstOrNull;
    } catch (e, s) {
      developer.log('Next appointment failed', error: e, stackTrace: s);
      return null;
    }
  }

  /// The insurance companies of the filter, or none when they could not be
  /// loaded: only the insurance option is hidden, the home still shows.
  Future<List<InsuranceCompany>> _insuranceCompanies() async {
    try {
      return await _clinics.insuranceCompanies();
    } catch (e, s) {
      developer.log('Insurance companies failed', error: e, stackTrace: s);
      return const [];
    }
  }

  /// Language switch: shows the server texts already loaded in [lang].
  /// No request is made; nothing happens before the first load finishes.
  void relocalize(String lang) {
    final feed = state.feed;
    final remote = _adverts.localized(lang);
    if (feed == null || remote == null) return;
    final next =
        _appointments.localized(AppointmentsTab.upcoming, lang)?.firstOrNull ??
        feed.nextAppointment;
    emit(
      state.copyWith(
        feed: _withRemote(feed, remote, next),
        insuranceCompanies: _clinics.localizedInsuranceCompanies(lang),
      ),
    );
    // The server orders names by the language they are asked in.
    if (state.sort == HomeSort.az || state.sort == HomeSort.za) _refreshList();
  }

  HomeFeed _withRemote(
    HomeFeed current,
    HomeRemote remote,
    Appointment? next, {
    List<Clinic>? clinics,
  }) => current.withRemote(
    nextAppointment: next,
    banners: [
      for (final a in remote.adverts)
        if (a.type == 'banner')
          HomeBanner(
            clinicId: '${a.branchId}',
            clinicLabel: '',
            imageUrl: a.imageUrl,
          ),
    ],
    offers: remote.offers,
    clinics: clinics ?? remote.clinics,
  );

  /// Sign-out: the next account must not see this one's home.
  void reset() {
    _filter = const HomeFilter();
    _sort = HomeSort.az;
    _listRequest++;
    emit(const HomeState());
  }

  /// "عرض النتائج (n)" for a filter not applied yet.
  Future<int> countFor(HomeFilter f) => _adverts.count(HomeQuery(filter: f));

  Future<void> applyFilter(HomeFilter f) {
    _filter = f;
    return _refreshList();
  }

  Future<void> setSort(HomeSort s) {
    _sort = s;
    return _refreshList();
  }

  /// The first page of the list for the filter and sort asked for.
  Future<void> _refreshList() async {
    final request = ++_listRequest;
    final filter = _filter;
    final sort = _sort;
    emit(state.copyWith(refreshing: true, loadingMore: false));
    try {
      GeoPoint? place;
      if (sort == HomeSort.nearest) {
        place = await _location?.current();
        if (place == null) {
          throw const LocationException(LocationIssue.unavailable);
        }
        if (isClosed || request != _listRequest) return;
      }
      final result = await _adverts.fetchClinics(
        HomeQuery(filter: filter, sort: sort, place: place),
      );
      if (isClosed || request != _listRequest) return;
      emit(
        state.copyWith(
          filter: filter,
          sort: sort,
          place: place,
          feed: state.feed?.withClinics(result.clinics),
          total: result.total,
          page: 1,
          refreshing: false,
        ),
      );
    } catch (e, stack) {
      developer.log('Clinic list failed', error: e, stackTrace: stack);
      if (isClosed || request != _listRequest) return;
      _filter = state.filter;
      _sort = state.sort;
      emit(state.listFailed(e is LocationException ? e.issue : null));
    }
  }

  Future<void> loadMore() async {
    final feed = state.feed;
    if (feed == null ||
        state.loadingMore ||
        state.refreshing ||
        !state.hasMore) {
      return;
    }
    final request = _listRequest;
    final page = state.page + 1;
    emit(state.copyWith(loadingMore: true));
    try {
      final result = await _adverts.fetchClinics(_shownQuery, page: page);
      if (isClosed || request != _listRequest) return;
      emit(
        state.copyWith(
          feed: state.feed!.withClinics([...state.clinics, ...result.clinics]),
          // An empty page ends the list whatever the old total said.
          total: result.clinics.isEmpty ? state.clinics.length : result.total,
          page: page,
          loadingMore: false,
        ),
      );
    } catch (e, s) {
      // The pages shown stay; scrolling again retries.
      developer.log('Clinic page failed', error: e, stackTrace: s);
      if (isClosed || request != _listRequest) return;
      emit(state.copyWith(loadingMore: false));
    }
  }
}
