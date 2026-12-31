import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/core/l10n/l10n.dart';
import 'package:urclinic_patient_app/core/locale/app_locale_cubit.dart';
import 'package:urclinic_patient_app/core/storage/locale_storage.dart';
import 'package:urclinic_patient_app/core/utils/days_left.dart';
import 'package:urclinic_patient_app/data/models/social_auth.dart';
import 'package:urclinic_patient_app/features/settings/cubit/delete_account_cubit.dart';
import 'package:urclinic_patient_app/core/widgets/app_controls.dart';
import 'package:urclinic_patient_app/data/models/app_settings.dart';
import 'package:urclinic_patient_app/data/repositories/app_settings_repository.dart';
import 'package:urclinic_patient_app/data/repositories/auth_repository.dart';
import 'package:urclinic_patient_app/data/repositories/profile_repository.dart';
import 'package:urclinic_patient_app/features/auth/cubit/auth_session_cubit.dart';
import 'package:urclinic_patient_app/features/profile/cubit/profile_cubits.dart';
import 'package:urclinic_patient_app/features/settings/view/settings_screen.dart';
import 'package:urclinic_patient_app/features/settings/view/about_screen.dart';

class _FakeSettings implements AppSettingsRepository {
  @override
  Future<AppSettings> load({bool refresh = false}) async => const AppSettings(
    privacyUrl: 'https://x/privacy',
    termsUrl: 'https://x/terms',
    helpUrl: 'https://x/help',
    cancellationUrl: 'https://x/cancel',
    aboutUrl: 'https://x/about',
  );
}

/// Only what the settings screens read; nothing else of the auth API is used.
class _FakeAuth implements AuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;

  @override
  Future<DateTime?> deleteAccount({
    String? password,
    SocialProvider? provider,
  }) async => null;
}

Widget _app(Widget child) => MultiRepositoryProvider(
  providers: [
    RepositoryProvider<ProfileRepository>(
      create: (_) => MockProfileRepository(),
    ),
    RepositoryProvider<AuthRepository>(create: (_) => _FakeAuth()),
    RepositoryProvider<AppSettingsRepository>(create: (_) => _FakeSettings()),
  ],
  child: MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => AppLocaleCubit(LocaleStorage())),
      BlocProvider(create: (_) => AuthSessionCubit(_FakeAuth())),
      BlocProvider(create: (c) => ProfileCubit(c.read<ProfileRepository>())),
    ],
    child: MaterialApp(
      locale: const Locale('ar'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Directionality(textDirection: TextDirection.rtl, child: child),
    ),
  ),
);

void main() {
  testWidgets('I1: notifications on, toggles off (I1-NotifOff)', (t) async {
    await t.pumpWidget(_app(const SettingsScreen()));
    final toggle = find.byType(AppToggle);
    expect(t.widget<AppToggle>(toggle).value, isTrue);
    await t.tap(toggle);
    await t.pump();
    expect(t.widget<AppToggle>(toggle).value, isFalse);
    for (final s in ['لغة', 'العربية', 'تغيير كلمة المرور', 'حذف الحساب']) {
      expect(find.text(s), findsOneWidget, reason: s);
    }
  });

  testWidgets('I3: delete dialog text (60 days)', (t) async {
    await t.pumpWidget(_app(const SettingsScreen()));
    await t.tap(find.text('حذف الحساب'));
    await t.pumpAndSettle();
    expect(find.text('تأكيد طلب الحذف'), findsOneWidget);
    expect(find.textContaining('بعد ٦٠ يوم'), findsOneWidget);
  });

  testWidgets('I5: six items', (t) async {
    await t.pumpWidget(_app(const AboutScreen()));
    await t.pumpAndSettle();
    for (final s in [
      'سياسة الخصوصية',
      'الشروط والأحكام',
      'المساعدة والدعم',
      'سياسة الإلغاء',
      'طلب حذف البيانات',
      'من نحن',
    ]) {
      expect(find.text(s), findsOneWidget, reason: s);
    }
  });

  test('I4 days left, rounded up and never negative', () {
    final now = DateTime(2027, 1, 1, 12);
    expect(daysLeft(now.add(const Duration(days: 60)), now: now), 60);
    expect(daysLeft(now.add(const Duration(hours: 1)), now: now), 1);
    expect(daysLeft(now.subtract(const Duration(days: 2)), now: now), 0);
  });

  test('a deletion without a restore date counts 60 days', () async {
    final now = DateTime(2027, 1, 1);
    final cubit = DeleteAccountCubit(_FakeAuth(), null, now: () => now);
    await cubit.submit('secret');
    expect(cubit.state.status, DeleteAccountStatus.done);
    expect(cubit.state.restoreUntil, DateTime(2027, 3, 2));
  });

  test('a page without a link is left out of the list', () {
    const settings = AppSettings(privacyUrl: 'https://x/privacy');
    expect(settings.urlOf(LegalPage.terms), isNull);
    expect(settings.urlOf(LegalPage.privacy), 'https://x/privacy');
  });

  test('GET /app-settings maps the links and ignores empty ones', () {
    final s = AppSettings.fromJson({
      'contact': {'whatsapp': '1', 'whatsappUrl': 'https://wa.me/1'},
      'about': {'privacyPolicyUrl': '', 'termsUrl': 'https://x/terms'},
    });
    expect(s.whatsappUrl, 'https://wa.me/1');
    expect(s.privacyUrl, isNull);
    expect(s.termsUrl, 'https://x/terms');
  });
}
