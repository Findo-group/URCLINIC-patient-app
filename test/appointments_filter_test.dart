import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/core/l10n/l10n.dart';
import 'package:urclinic_patient_app/data/models/appointment.dart';
import 'package:urclinic_patient_app/data/models/appointment_filter.dart';
import 'package:urclinic_patient_app/data/repositories/api_appointment_repository.dart';
import 'package:urclinic_patient_app/data/repositories/appointment_repository.dart';
import 'package:urclinic_patient_app/data/repositories/profile_repository.dart';
import 'package:urclinic_patient_app/features/appointments/cubit/appointments_cubit.dart';
import 'package:urclinic_patient_app/features/appointments/widgets/appointments_filter_sheet.dart';

import 'support/fake_api.dart';

const _page = {'data': <Object>[], 'last_page': 1, 'total': 4};

FakeApi _api() => FakeApi({
  'GET /appointments': const FakeReply(_page),
  'GET /appointments/filters': const FakeReply({
    'doctors': [
      {
        'id': 2,
        'name': {'ar': 'سارة', 'en': 'Sara'},
        'branchId': 7,
      },
    ],
    'branches': [
      {
        'id': 7,
        'clinicName': {'ar': 'عيادة', 'en': 'Clinic'},
        'name': {'ar': 'السالمية', 'en': 'Salmiya'},
      },
    ],
  }),
});

void main() {
  const filter = AppointmentFilter(patient: 'me', doctorId: 2, branchId: 7);

  test('the filter is sent with the tab; "الكل" sends nothing', () async {
    final api = _api();
    final repo = ApiAppointmentRepository(api.dio());
    await repo.list(AppointmentsTab.upcoming, filter: filter);
    await repo.list(AppointmentsTab.upcoming);

    final calls = api.to('GET /appointments').toList();
    expect(calls.first.queryParameters, {
      'group': 'upcoming',
      'page': 1,
      'patient': 'me',
      'doctorId': 2,
      'branchId': 7,
    });
    expect(calls.last.queryParameters, {'group': 'upcoming', 'page': 1});
  });

  test('count is the total without a group', () async {
    final api = _api();
    expect(await ApiAppointmentRepository(api.dio()).count(filter), 4);
    expect(
      api.to('GET /appointments').single.queryParameters.containsKey('group'),
      isFalse,
    );
  });

  test('choices: doctors with their branch', () async {
    final choices = await ApiAppointmentRepository(_api().dio())
        .filterChoices();
    expect(choices.branches.single.label, 'عيادة – السالمية');
    expect(choices.doctors.single.name, 'د. سارة');
    expect(choices.doctors.single.branch, 'عيادة – السالمية');
  });

  test('the filter stays when the tab changes', () async {
    final api = _api();
    final cubit = AppointmentsCubit(ApiAppointmentRepository(api.dio()));
    await cubit.applyFilter(filter);
    await cubit.selectTab(AppointmentsTab.completed);

    expect(cubit.state.filter, filter);
    expect(api.to('GET /appointments').last.queryParameters['doctorId'], 2);
    await cubit.clearFilter();
    expect(cubit.state.filter.isActive, isFalse);
  });

  testWidgets('the sheet loads its choices and counts', (t) async {
    AppointmentFilter? applied;
    await t.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<AppointmentRepository>(
            create: (_) => MockAppointmentRepository(),
          ),
          RepositoryProvider<ProfileRepository>(
            create: (_) => MockProfileRepository(),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  applied = await showAppointmentsFilterSheet(
                    context,
                    initial: const AppointmentFilter(),
                  ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.tap(find.text('أنا'));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('عرض النتائج'));
    await t.pumpAndSettle();
    expect(applied?.patient, AppointmentFilter.me);
  });
}
