import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/models/account.dart';
import 'package:urclinic_patient_app/data/models/social_auth.dart';
import 'package:urclinic_patient_app/data/models/verification_challenge.dart';
import 'package:urclinic_patient_app/data/repositories/profile_repository.dart';
import 'package:urclinic_patient_app/features/profile/cubit/edit_profile_cubit.dart';
import 'package:urclinic_patient_app/features/profile/cubit/profile_cubits.dart';

class _Repo extends MockProfileRepository {
  final sent = <String?>[];

  @override
  Future<VerificationChallenge> requestEmailChange(
    String email, {
    String? password,
    SocialCredential? proof,
  }) async {
    sent.add(password);
    if (password != 'right') {
      final options = RequestOptions(path: '/me/email/challenge');
      throw DioException(
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: 422,
          data: {'message': 'invalid_credentials'},
        ),
      );
    }
    return super.requestEmailChange(email);
  }
}

void main() {
  test('a new email asks for the password, again when it is wrong', () async {
    final repo = _Repo();
    final profile = ProfileCubit(repo);
    await profile.load();
    final p = profile.state.profile!;
    final cubit = EditProfileCubit(
      repo,
      profile,
      account: const Account(
        id: 1,
        firstName: 'a',
        middleName: 'b',
        familyName: 'c',
        phone: '',
        email: '',
        emailVerified: true,
      ),
    );

    await cubit.save(
      EditProfileInput(
        firstName: p.firstName,
        secondName: p.secondName,
        lastName: p.lastName,
        civilId: '294012200000',
        civilCountry: p.civilCountry,
        email: 'new@example.com',
        phone: p.phone.replaceAll(RegExp(r'\D'), ''),
        address: p.address,
        gender: p.gender,
        birthDate: p.birthDate,
      ),
    );
    expect(cubit.state.passwordRequest?.wrong, isFalse);
    expect(repo.sent, isEmpty);

    await cubit.emailPassword('nope');
    expect(cubit.state.passwordRequest?.wrong, isTrue);

    await cubit.emailPassword('right');
    expect(cubit.state.passwordRequest, isNull);
    expect(cubit.state.pending?.kind, ContactKind.email);
  });
}
