import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failure.dart';
import '../../../core/utils/external_launcher.dart';
import '../../../data/models/app_settings.dart';
import '../../../data/models/patient.dart';
import '../../../data/repositories/app_settings_repository.dart';
import '../../../data/repositories/profile_repository.dart';

enum ProfileStatus { loading, ready, failure }

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.loading,
    this.profile,
    this.offline = false,
    this.saving = false,
  });

  final ProfileStatus status;
  final UserProfile? profile;

  /// The load failed for lack of internet (only when [status] is failure).
  final bool offline;

  /// "تحديث" request in flight (H2).
  final bool saving;

  ProfileState copyWith({
    ProfileStatus? status,
    UserProfile? profile,
    bool? offline,
    bool? saving,
  }) => ProfileState(
    status: status ?? this.status,
    profile: profile ?? this.profile,
    offline: offline ?? this.offline,
    saving: saving ?? this.saving,
  );

  @override
  List<Object?> get props => [status, profile, offline, saving];
}

/// H1 / H2: the account holder. Lives at app level: the splash loads it once
/// after sign-in, and the profile and edit screens read it without loading.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repo, {this._settings}) : super(const ProfileState());

  final ProfileRepository _repo;
  final AppSettingsRepository? _settings;

  /// "تواصل معنا": the company's contact details (`GET /app-settings`), or
  /// null when they cannot be loaded.
  Future<AppSettings?> contactInfo() async {
    try {
      return await _settings?.load();
    } catch (e, s) {
      developer.log('Contact info failed', error: e, stackTrace: s);
      return null;
    }
  }

  /// Opens the chosen way to reach the company. False when it cannot open.
  Future<bool> contact(ContactChoice choice, AppSettings info) async {
    final url = info.whatsappUrl;
    final phone = info.whatsapp;
    return switch (choice) {
      ContactChoice.whatsapp when url != null => ExternalLauncher.open(url),
      ContactChoice.whatsapp when phone != null =>
        ExternalLauncher.whatsappChat(phone),
      ContactChoice.call when phone != null => ExternalLauncher.call(phone),
      _ => false,
    };
  }

  /// The first load (and a retry after a failure) shows the loading state; a
  /// refresh keeps the current profile.
  Future<void> load() async {
    final hasContent = state.profile != null;
    if (!hasContent) emit(const ProfileState());
    try {
      final p = await _repo.profile();
      if (isClosed) return;
      emit(ProfileState(status: ProfileStatus.ready, profile: p));
    } catch (e, s) {
      developer.log('Profile load failed', error: e, stackTrace: s);
      if (isClosed || hasContent) return;
      emit(
        ProfileState(status: ProfileStatus.failure, offline: isNetworkError(e)),
      );
    }
  }

  /// "إعادة الإرسال" on the verify-your-email banner. True when the link was
  /// sent again.
  Future<bool> resendVerification() async {
    try {
      await _repo.sendEmailVerification();
      return true;
    } catch (e, s) {
      developer.log('Verification resend failed', error: e, stackTrace: s);
      return false;
    }
  }

  /// H2 "تحديث": saves the name, gender, birth date (and civil ID / address
  /// when asked). Returns null when saved, else the failure to show.
  Future<Failure?> update(
    UserProfile edited, {
    bool sendCivil = false,
    bool sendAddress = false,
  }) async {
    if (state.saving) return const Failure(code: 'busy');
    emit(state.copyWith(saving: true));
    try {
      final saved = await _repo.updateProfile(
        edited,
        sendCivil: sendCivil,
        sendAddress: sendAddress,
      );
      if (isClosed) return null;
      emit(
        ProfileState(
          status: ProfileStatus.ready,
          // The API profile has no unread count: keep the one already shown.
          profile: saved.copyWith(
            unreadNotifications: edited.unreadNotifications,
            locale: state.profile?.locale ?? saved.locale,
            notificationsOn:
                state.profile?.notificationsOn ?? saved.notificationsOn,
          ),
        ),
      );
      return null;
    } catch (e, s) {
      developer.log('Profile update failed', error: e, stackTrace: s);
      if (!isClosed) emit(state.copyWith(saving: false));
      return e is DioException
          ? Failure.fromDio(e)
          : const Failure(code: 'unknown');
    }
  }

  /// After a phone or email change was confirmed: reads the new values from
  /// the server and keeps the unread count already shown.
  Future<void> refresh() async {
    final current = state.profile;
    try {
      final p = await _repo.profile();
      if (isClosed) return;
      emit(
        ProfileState(
          status: ProfileStatus.ready,
          profile: p.copyWith(
            unreadNotifications: current?.unreadNotifications,
          ),
        ),
      );
    } catch (e, s) {
      developer.log('Profile refresh failed', error: e, stackTrace: s);
    }
  }

  /// Settings language: saves it on the server, then updates the profile so
  /// the app applies it. Returns false (nothing changed) when the save fails.
  Future<bool> setLocale(String code) async {
    try {
      await _repo.updateLocale(code);
      if (isClosed) return false;
      final p = state.profile;
      if (p != null) emit(state.copyWith(profile: p.copyWith(locale: code)));
      return true;
    } catch (e, s) {
      developer.log('Locale update failed', error: e, stackTrace: s);
      return false;
    }
  }

  /// Settings notifications switch: saves it on the server, then updates the
  /// profile. Returns false (nothing changed) when the save fails.
  Future<bool> setNotifications(bool on) async {
    try {
      await _repo.updateNotifications(on);
      if (isClosed) return false;
      final p = state.profile;
      if (p != null) {
        emit(state.copyWith(profile: p.copyWith(notificationsOn: on)));
      }
      return true;
    } catch (e, s) {
      developer.log('Notifications update failed', error: e, stackTrace: s);
      return false;
    }
  }

  /// Sign-out: the next account must not see this one's data.
  void reset() => emit(const ProfileState());
}

enum MedicalStatus { loading, ready, failure }

class MedicalState extends Equatable {
  const MedicalState({
    this.status = MedicalStatus.loading,
    this.questions = const [],
    this.offline = false,
    this.saveFailures = 0,
  });

  final MedicalStatus status;
  final List<MedicalQuestion> questions;

  /// The load failed for lack of internet (vs. an unknown error).
  final bool offline;

  /// How many times saving an answer failed: the screen shows a message when
  /// it goes up.
  final int saveFailures;

  MedicalState copyWith({
    MedicalStatus? status,
    List<MedicalQuestion>? questions,
    bool? offline,
    int? saveFailures,
  }) => MedicalState(
    status: status ?? this.status,
    questions: questions ?? this.questions,
    offline: offline ?? this.offline,
    saveFailures: saveFailures ?? this.saveFailures,
  );

  @override
  List<Object?> get props => [status, questions, offline, saveFailures];
}

/// H3 medical file: yes / no answers, saved as they are given. The reports
/// have their own cubit.
class MedicalCubit extends Cubit<MedicalState> {
  MedicalCubit(this._repo, {required this.lang, this.dependantId})
    : super(const MedicalState()) {
    load();
  }

  final ProfileRepository _repo;

  /// Null = the account holder's own file.
  final String? dependantId;

  /// Language of the question texts.
  final String lang;

  Future<void> load() async {
    emit(const MedicalState());
    try {
      final m = await _repo.medical(lang, dependantId: dependantId);
      if (isClosed) return;
      emit(MedicalState(status: MedicalStatus.ready, questions: m.questions));
    } catch (e, s) {
      developer.log('Medical file load failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(
        MedicalState(status: MedicalStatus.failure, offline: isNetworkError(e)),
      );
    }
  }

  /// Shows the answer at once, then saves; if saving fails the answer goes
  /// back to what it was.
  Future<void> answer(int questionId, bool value) async {
    final before = state.questions;
    final after = [
      for (final q in before) q.id == questionId ? q.withAnswer(value) : q,
    ];
    emit(state.copyWith(questions: after));
    try {
      await _repo.saveMedical(after, dependantId: dependantId);
    } catch (e, s) {
      developer.log('Medical answer save failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(
        state.copyWith(questions: before, saveFailures: state.saveFailures + 1),
      );
    }
  }
}
