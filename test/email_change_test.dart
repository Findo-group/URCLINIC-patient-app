import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/core/utils/phone_validation.dart';
import 'package:urclinic_patient_app/data/mock/mock_data.dart';
import 'package:urclinic_patient_app/features/auth/cubit/signup_validator.dart';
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

Future<EditProfileCubit> _cubit(MockProfileRepository repo) async {
  final profile = ProfileCubit(repo);
  await profile.load();
  return EditProfileCubit(repo, profile);
}

EditProfileInput _input({String? email, String? phone}) {
  final p = MockData.user;
  return EditProfileInput(
    firstName: p.firstName,
    secondName: p.secondName,
    lastName: p.lastName,
    civilId: '294012200000',
    civilCountry: p.civilCountry,
    email: email ?? p.email,
    phone: phone ?? kuwaitLocalPhone(p.phone),
    address: p.address,
    gender: p.gender,
    birthDate: p.birthDate,
  );
}

class _RefusingRepo extends MockProfileRepository {
  @override
  Future<VerificationChallenge> requestPhoneChange(String phone) async {
    final options = RequestOptions(path: '/me/phone/challenge');
    throw DioException(
      requestOptions: options,
      response: Response(
        requestOptions: options,
        statusCode: 422,
        data: {
          'errors': {
            'phone': ['هذا هو رقم هاتفك الحالي.'],
          },
        },
      ),
    );
  }
}

void main() {
  test('a new phone alone asks for its code', () async {
    final cubit = await _cubit(MockProfileRepository());
    await cubit.save(_input(phone: '55555012'));
    expect(cubit.state.pending?.kind, ContactKind.phone);
    expect(cubit.state.passwordRequest, isNull);
  });

  test('email and phone cannot change together', () async {
    final cubit = await _cubit(MockProfileRepository());
    await cubit.save(_input(email: 'new@example.com', phone: '55555012'));
    expect(cubit.state.errors.values, contains(SignupIssue.oneContact));
    expect(cubit.state.pending, isNull);
  });

  test('a new phone must be a mobile number', () async {
    final cubit = await _cubit(MockProfileRepository());
    await cubit.save(_input(phone: '22223333'));
    expect(cubit.state.errors.values, contains(SignupIssue.phoneMobile));
  });

  test("the server's reason is shown under the phone", () async {
    final cubit = await _cubit(_RefusingRepo());
    await cubit.save(_input(phone: '55555012'));
    expect(cubit.state.serverErrors.values, ['هذا هو رقم هاتفك الحالي.']);
  });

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
