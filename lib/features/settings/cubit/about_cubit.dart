import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../core/utils/external_launcher.dart';
import '../../../data/models/app_settings.dart';
import '../../../data/repositories/app_settings_repository.dart';

enum AboutStatus { loading, ready, failure }

class AboutState extends Equatable {
  const AboutState({
    this.status = AboutStatus.loading,
    this.settings = const AppSettings(),
    this.offline = false,
  });

  final AboutStatus status;
  final AppSettings settings;

  /// The load failed for lack of internet (vs. an unknown error).
  final bool offline;

  /// The information pages that have a link, in the order of the list.
  List<LegalPage> get pages => [
    for (final p in LegalPage.values)
      if (settings.urlOf(p) != null) p,
  ];

  @override
  List<Object?> get props => [status, settings, offline];
}

/// "حول التطبيق": the information pages are the server's links, opened
/// outside the app.
class AboutCubit extends Cubit<AboutState> {
  AboutCubit(this._repo) : super(const AboutState()) {
    load();
  }

  final AppSettingsRepository _repo;

  Future<void> load() async {
    emit(const AboutState());
    try {
      final settings = await _repo.load(refresh: true);
      if (isClosed) return;
      emit(AboutState(status: AboutStatus.ready, settings: settings));
    } catch (e, s) {
      developer.log('App settings load failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(AboutState(status: AboutStatus.failure, offline: isNetworkError(e)));
    }
  }

  /// Opens [page]; false when it has no link or nothing can open it.
  Future<bool> open(LegalPage page) async {
    final url = state.settings.urlOf(page);
    return url != null && await ExternalLauncher.open(url);
  }
}
