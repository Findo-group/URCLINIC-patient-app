import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/core/error/failure.dart';
import 'package:urclinic_patient_app/data/repositories/auth_repository.dart';
import 'package:urclinic_patient_app/features/auth/cubit/reset_password_cubit.dart';

class _Auth implements AuthRepository {
  String? sent;
  Failure? resetFailure;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;

  @override
  Future<void> verifyResetCode(String email, String code) async {
    if (code != '042713') throw const Failure(code: 'invalid_token');
  }

  @override
  Future<void> resetPassword(
    String email,
    String token,
    String password,
  ) async {
    if (resetFailure != null) throw resetFailure!;
    sent = '$email $token $password';
  }
}

void main() {
  late _Auth auth;
  late ResetPasswordCubit cubit;

  setUp(() {
    auth = _Auth();
    cubit = ResetPasswordCubit(auth, email: 'a@b.com');
  });
  tearDown(() => cubit.close());

  test('a wrong code stays on the code step', () async {
    cubit.setCode('111111');
    await cubit.verify();
    expect(cubit.state.step, ResetPasswordStep.code);
    expect(cubit.state.codeRejected, isTrue);
  });

  test('code, then a checked password, then done', () async {
    cubit.setCode('042713');
    await cubit.verify();
    expect(cubit.state.step, ResetPasswordStep.password);

    await cubit.submit('short', 'short');
    expect(cubit.state.issue, NewPasswordIssue.tooShort);
    await cubit.submit('long-enough', 'different');
    expect(cubit.state.issue, NewPasswordIssue.mismatch);

    await cubit.submit('long-enough', 'long-enough');
    expect(cubit.state.step, ResetPasswordStep.done);
    expect(auth.sent, 'a@b.com 042713 long-enough');
  });

  test('a code that expired meanwhile goes back to the code step', () async {
    cubit.setCode('042713');
    await cubit.verify();
    auth.resetFailure = const Failure(code: 'invalid_token');
    await cubit.submit('long-enough', 'long-enough');
    expect(cubit.state.step, ResetPasswordStep.code);
  });
}
