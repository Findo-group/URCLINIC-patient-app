import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/repositories/api_profile_repository.dart';
import 'package:urclinic_patient_app/features/profile/cubit/profile_cubits.dart';

import 'support/fake_api.dart';

Future<void> settle() async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

FakeApi _api({int putStatus = 204}) => FakeApi({
  'GET /medical-questions': const FakeReply([
    {
      'id': 1,
      'name': {'ar': 'هل لديك الضغط؟', 'en': 'High blood pressure?'},
    },
    {
      'id': 2,
      'name': {'ar': 'هل أنت مريض سكر؟', 'en': 'Diabetic?'},
    },
  ]),
  'GET /medical-file': const FakeReply({
    'answers': [
      {'questionId': 2, 'answer': true},
    ],
    'reports': <Object>[],
  }),
  'PUT /medical-file': FakeReply(null, status: putStatus),
});

void main() {
  test('GET: questions in the app language, with the saved answers', () async {
    final repo = ApiProfileRepository(_api().dio());
    final m = await repo.medical('en');
    expect(m.questions.map((q) => q.text), [
      'High blood pressure?',
      'Diabetic?',
    ]);
    expect(m.questions.map((q) => q.answer), [null, true]);
  });

  test(
    'an answer is shown at once and PUT with every answered question',
    () async {
      final api = _api();
      final c = MedicalCubit(ApiProfileRepository(api.dio()), lang: 'ar');
      await settle();
      await c.answer(1, false);
      expect(c.state.questions.map((q) => q.answer), [false, true]);
      final sent = api.to('PUT /medical-file').single.data as Map;
      expect(sent['answers'], [
        {'questionId': 1, 'answer': false},
        {'questionId': 2, 'answer': true},
      ]);
    },
  );

  test(
    'a failed save puts the answer back and raises the failure count',
    () async {
      final c = MedicalCubit(
        ApiProfileRepository(_api(putStatus: 500).dio()),
        lang: 'ar',
      );
      await settle();
      await c.answer(1, false);
      expect(c.state.questions.first.answer, isNull);
      expect(c.state.saveFailures, 1);
    },
  );
}
