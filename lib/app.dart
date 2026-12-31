import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:urclinic_patient_app/data/repositories/api_appointment_repository.dart';
import 'package:urclinic_patient_app/data/repositories/api_clinic_repository.dart';
import 'package:urclinic_patient_app/data/datasources/report_picker.dart';
import 'package:urclinic_patient_app/data/repositories/api_medical_repository.dart';
import 'package:urclinic_patient_app/data/repositories/api_profile_repository.dart';
import 'package:urclinic_patient_app/data/repositories/medical_repository.dart';
import 'package:urclinic_patient_app/data/repositories/home_repository.dart';

import 'core/l10n/l10n.dart';
import 'core/locale/app_locale_cubit.dart';
import 'core/router/app_router.dart';
import 'core/router/app_routes.dart';
import 'core/storage/token_storage.dart';
import 'core/network/api_client.dart';
import 'core/storage/locale_storage.dart';
import 'core/theme/app_theme.dart';

import 'data/repositories/appointment_repository.dart';
import 'data/repositories/clinic_repository.dart';
import 'data/repositories/api_notification_repository.dart';
import 'data/repositories/notification_repository.dart';
import 'data/repositories/app_settings_repository.dart';
import 'data/repositories/profile_repository.dart';

import 'data/datasources/auth_remote_datasource.dart';
import 'data/datasources/social_auth_datasource.dart';
import 'data/datasources/push_messaging.dart';
import 'data/datasources/location_source.dart';
import 'data/repositories/push_repository.dart';
import 'features/notifications/cubit/push_cubit.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'features/auth/cubit/auth_session_cubit.dart';
import 'features/home/cubit/home_cubit.dart';
import 'features/profile/cubit/profile_cubits.dart';
import 'data/repositories/auth_repository.dart';

class UrclinicPatientApp extends StatelessWidget {
  const UrclinicPatientApp({
    super.key,
    required this.localeCubit,
    this.push = const NoPushMessaging(),
  });

  final AppLocaleCubit localeCubit;
  final PushMessaging push;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<TokenStorage>(create: (_) => TokenStorage()),
        RepositoryProvider<LocaleStorage>(create: (_) => LocaleStorage()),
        RepositoryProvider<ApiClient>(
          create: (context) => ApiClient(
            context.read<TokenStorage>(),
            context.read<LocaleStorage>(),
          ),
        ),

        // تعتمد على ApiClient، لذلك تأتي بعده
        RepositoryProvider<AuthRemoteDataSource>(
          create: (context) =>
              AuthRemoteDataSource(context.read<ApiClient>().dio),
        ),
        RepositoryProvider<SocialAuthDataSource>(
          create: (_) => SocialAuthDataSource(),
        ),
        RepositoryProvider<AuthRepository>(
          create: (context) => AuthRepositoryImpl(
            context.read<AuthRemoteDataSource>(),
            context.read<TokenStorage>(),
            context.read<SocialAuthDataSource>(),
          ),
        ),
        RepositoryProvider<HomeRepository>(
          create: (context) => HomeRepository(context.read<ApiClient>().dio),
        ),
        RepositoryProvider<AppointmentRepository>(
          create: (context) =>
              ApiAppointmentRepository(context.read<ApiClient>().dio),
        ),

        // Other repositories (mock)
        RepositoryProvider<ClinicRepository>(
          create: (context) =>
              ApiClinicRepository(context.read<ApiClient>().dio),
        ),
        RepositoryProvider<NotificationRepository>(
          create: (context) =>
              ApiNotificationRepository(context.read<ApiClient>().dio),
        ),
        RepositoryProvider<PushRepository>(
          create: (context) =>
              PushRepository(context.read<ApiClient>().dio, push),
        ),
        RepositoryProvider<MedicalRepository>(
          create: (context) =>
              ApiMedicalRepository(context.read<ApiClient>().dio),
        ),
        RepositoryProvider<ReportPicker>(create: (_) => DeviceReportPicker()),
        RepositoryProvider<LocationSource>(
          create: (_) => const DeviceLocationSource(),
        ),
        RepositoryProvider<AppSettingsRepository>(
          create: (context) =>
              ApiAppSettingsRepository(context.read<ApiClient>().dio),
        ),
        RepositoryProvider<ProfileRepository>(
          create: (context) =>
              ApiProfileRepository(context.read<ApiClient>().dio),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AppLocaleCubit>.value(value: localeCubit),
          BlocProvider<AuthSessionCubit>(
            create: (context) {
              final session = AuthSessionCubit(
                context.read<AuthRepository>(),
                beforeLogout: context.read<PushRepository>().unregister,
              );
              context.read<ApiClient>().onSessionExpired = session.expire;
              unawaited(session.restoreSession());
              return session;
            },
          ),
          BlocProvider<PushCubit>(
            create: (context) => PushCubit(
              context.read<PushRepository>(),
              context.read<NotificationRepository>(),
            ),
          ),
          // App level: the splash loads both once after sign-in.
          BlocProvider<ProfileCubit>(
            create: (context) => ProfileCubit(
              context.read<ProfileRepository>(),
              settings: context.read<AppSettingsRepository>(),
            ),
          ),
          BlocProvider<HomeCubit>(
            create: (context) => HomeCubit(
              context.read<ClinicRepository>(),
              context.read<HomeRepository>(),
              context.read<AppointmentRepository>(),
              notifications: context.read<NotificationRepository>(),
              location: context.read<LocationSource>(),
              autoLoad: false,
            ),
          ),
        ],
        child: const _LocalizedApp(),
      ),
    );
  }
}

class _LocalizedApp extends StatelessWidget {
  const _LocalizedApp();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppLocaleCubit, Locale>(
      builder: (context, locale) => MaterialApp.router(
        onGenerateTitle: (context) => context.l10n.commonAppName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        routerConfig: appRouter,
        locale: locale,
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => MultiBlocListener(
          listeners: [
            BlocListener<AuthSessionCubit, AuthSessionState>(
              listenWhen: (previous, current) =>
                  previous.status == AuthSessionStatus.authenticated &&
                  current.status == AuthSessionStatus.unauthenticated,
              listener: (context, state) => appRouter.go(AppRoutes.login),
            ),
            // Signed in (splash or login): load what the tabs show, once.
            BlocListener<AuthSessionCubit, AuthSessionState>(
              listenWhen: (previous, current) =>
                  previous.status != AuthSessionStatus.authenticated &&
                  current.status == AuthSessionStatus.authenticated,
              listener: (context, state) {
                unawaited(context.read<ProfileCubit>().load());
                unawaited(context.read<HomeCubit>().load());
                unawaited(context.read<PushCubit>().start());
              },
            ),
            // A push arrived or was opened: the home dot may be out of date.
            BlocListener<PushCubit, PushState>(
              listenWhen: (previous, current) =>
                  previous.changes != current.changes,
              listener: (context, state) =>
                  unawaited(context.read<HomeCubit>().refreshUnread()),
            ),
            // The account language (login, or saved from the settings).
            BlocListener<ProfileCubit, ProfileState>(
              listenWhen: (previous, current) =>
                  current.profile != null &&
                  previous.profile?.locale != current.profile?.locale,
              listener: (context, state) => context
                  .read<AppLocaleCubit>()
                  .applyServerLocale(state.profile!.locale),
            ),
            // Signed out: drop the previous account's data.
            BlocListener<AuthSessionCubit, AuthSessionState>(
              listenWhen: (previous, current) =>
                  previous.status == AuthSessionStatus.authenticated &&
                  current.status != AuthSessionStatus.authenticated,
              listener: (context, state) {
                context.read<ProfileCubit>().reset();
                context.read<HomeCubit>().reset();
                unawaited(context.read<PushCubit>().stop());
              },
            ),
          ],
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
