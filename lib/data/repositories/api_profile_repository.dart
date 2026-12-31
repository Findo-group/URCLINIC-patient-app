import 'package:dio/dio.dart';

import '../models/social_auth.dart';
import '../models/civil_country.dart';
import '../models/patient.dart';
import '../models/verification_challenge.dart';
import '../utils/server_text.dart';
import 'profile_repository.dart';

/// Account holder and dependants from the API. Medical file, content pages
/// and account deletion are not connected yet and still come from the mock.
class ApiProfileRepository extends MockProfileRepository {
  ApiProfileRepository(this._dio);

  final Dio _dio;

  /// GET /medical-questions and GET /medical-file: each question with the
  /// answer saved for it, if any.
  @override
  Future<MedicalProfile> medical(String lang, {String? dependantId}) async {
    final questions = await _dio.get<List<dynamic>>('/medical-questions');
    final file = await _dio.get<Map<String, dynamic>>(
      '/medical-file',
      queryParameters: {'dependantId': ?int.tryParse(dependantId ?? '')},
    );
    final answers = {
      for (final a in (file.data?['answers'] as List? ?? const []).cast<Map>())
        a['questionId'] as int: a['answer'] as bool,
    };
    return MedicalProfile(
      questions: [
        for (final q
            in (questions.data ?? const []).cast<Map<String, dynamic>>())
          MedicalQuestion(
            id: q['id'] as int,
            text: serverText(q['name'], lang),
            answer: answers[q['id'] as int],
          ),
      ],
    );
  }

  /// PUT /medical-file: only the answered questions are sent.
  @override
  Future<void> saveMedical(
    List<MedicalQuestion> questions, {
    String? dependantId,
  }) async {
    await _dio.put<void>(
      '/medical-file',
      data: {
        'answers': [
          for (final q in questions)
            if (q.answer != null) {'questionId': q.id, 'answer': q.answer},
        ],
        'dependantId': ?int.tryParse(dependantId ?? ''),
      },
    );
  }

  @override
  Future<UserProfile> profile() async {
    final r = await _dio.get<Map<String, dynamic>>('/me');
    return _profile(r.data ?? const <String, dynamic>{});
  }

  /// PUT /me. Phone and email are not sent (they change through the code
  /// routes). When the server answers without a body, the sent values are what
  /// was saved.
  @override
  Future<UserProfile> updateProfile(
    UserProfile profile, {
    bool sendCivil = false,
    bool sendAddress = false,
  }) async {
    final r = await _dio.put<Map<String, dynamic>>(
      '/me',
      data: {
        'name': {
          'first': profile.firstName,
          'middle': profile.secondName,
          'family': profile.lastName,
        },
        'birthDate': profile.birthDate.toIso8601String().substring(0, 10),
        'gender': profile.gender.name,
        if (sendCivil) ...{
          'civilId': profile.civilId,
          'civilCountry': profile.civilCountry.code,
        },
        if (sendAddress) 'address': profile.address,
      },
    );
    final data = r.data;
    return data == null || data.isEmpty ? profile : _profile(data);
  }

  static VerificationChallenge _challenge(Map<String, dynamic>? j) =>
      VerificationChallenge(
        challenge: j?['challenge'] as String? ?? '',
        expiresIn: j?['expiresIn'] as int? ?? 600,
        channel: j?['channel'] as String? ?? 'email',
      );

  @override
  Future<VerificationChallenge> requestPhoneChange(String phone) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/me/phone/challenge',
      data: {'phone': phone},
    );
    return _challenge(r.data);
  }

  @override
  Future<VerificationChallenge> resendPhoneCode(String challenge) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/me/phone/resend',
      data: {'challenge': challenge},
    );
    return _challenge(r.data);
  }

  @override
  Future<void> verifyPhoneChange(String challenge, String code) async {
    await _dio.post<void>(
      '/me/phone/verify',
      data: {'challenge': challenge, 'code': code},
    );
  }

  @override
  Future<VerificationChallenge> requestEmailChange(
    String email, {
    String? password,
    SocialCredential? proof,
  }) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/me/email/challenge',
      data: {
        'email': email,
        'currentPassword': ?password,
        if (proof != null) ...{
          'provider': proof.provider.name,
          'idToken': ?proof.idToken,
          'nonce': ?proof.nonce,
        },
      },
    );
    return _challenge(r.data);
  }

  @override
  Future<VerificationChallenge> resendEmailCode(String challenge) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/me/email/resend',
      data: {'challenge': challenge},
    );
    return _challenge(r.data);
  }

  @override
  Future<void> verifyEmailChange(
    String email,
    String challenge,
    String code,
  ) async {
    await _dio.put<void>(
      '/me/email',
      data: {'email': email, 'challenge': challenge, 'code': code},
    );
  }

  @override
  Future<void> sendEmailVerification() async {
    await _dio.post<void>('/me/email/verification');
  }

  static UserProfile _profile(Map<String, dynamic> p) {
    final name = p['name'] as Map<String, dynamic>? ?? const {};
    return UserProfile(
      firstName: name['first'] as String? ?? '',
      secondName: name['middle'] as String? ?? '',
      lastName: name['family'] as String? ?? '',
      email: p['email'] as String? ?? '',
      phone: p['phone'] as String? ?? '',
      birthDate: _date(p['birthDate']) ?? DateTime(1970),
      gender: _gender(p['gender']) ?? Gender.female,
      locale: p['locale'] == 'en' ? 'en' : 'ar',
      notificationsOn: p['notificationsOn'] as bool? ?? true,
      civilId: p['civilId'] as String? ?? '',
      civilCountry: CivilCountry.values.firstWhere(
        (c) => c.code == p['civilCountry'],
        orElse: () => CivilCountry.kw,
      ),
      address: p['address'] as String? ?? '',
      emailVerified: p['emailVerified'] as bool? ?? true,
    );
  }

  /// PUT /me/preferences. Only the language is sent.
  @override
  Future<void> updateLocale(String code) async {
    await _dio.put<Map<String, dynamic>>(
      '/me/preferences',
      data: {'locale': code},
    );
  }

  /// PUT /me/preferences. Only the notifications switch is sent.
  @override
  Future<void> updateNotifications(bool on) async {
    await _dio.put<Map<String, dynamic>>(
      '/me/preferences',
      data: {'notificationsOn': on},
    );
  }

  @override
  Future<List<Dependant>> dependants() async {
    final r = await _dio.get<List<dynamic>>('/dependants');
    return [
      for (final d in r.data ?? const []) _dependant(d as Map<String, dynamic>),
    ];
  }

  /// There is no GET /dependants/{id}: the row comes from the list.
  @override
  Future<Dependant> dependant(String id) async =>
      (await dependants()).firstWhere((d) => d.id == id);

  @override
  Future<Dependant> addDependant(DependantInput input) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/dependants',
      data: _body(input),
    );
    return _dependant(r.data!);
  }

  @override
  Future<Dependant> updateDependant(String id, DependantInput input) async {
    final r = await _dio.put<Map<String, dynamic>>(
      '/dependants/$id',
      data: _body(input, clearEmpty: true),
    );
    return _dependant(r.data!);
  }

  /// The optional fields that are empty are left out when adding. When
  /// editing ([clearEmpty]) they are sent as null, so the server clears them.
  static Map<String, dynamic> _body(
    DependantInput i, {
    bool clearEmpty = false,
  }) => {
    'name': {
      'first': i.firstName,
      if (clearEmpty || i.secondName != null) 'middle': i.secondName,
      if (clearEmpty || i.lastName != null) 'family': i.lastName,
    },
    'gender': i.gender.name,
    'birthDate': i.birthDate.toIso8601String().substring(0, 10),
    'relationship': i.relationship.name,
    if (i.civilId != null) ...{
      'civilId': i.civilId,
      'civilCountry': (i.civilCountry ?? CivilCountry.kw).code,
    } else if (clearEmpty)
      'civilId': null,
    if (clearEmpty || i.phone != null) 'phone': i.phone,
  };

  static Dependant _dependant(Map<String, dynamic> d) {
    final name = d['name'] as Map<String, dynamic>? ?? const {};
    return Dependant(
      id: '${d['id']}',
      firstName: name['first'] as String? ?? '',
      secondName: name['middle'] as String? ?? '',
      lastName: name['family'] as String? ?? '',
      relationship: Relationship.fromCode(d['relationship'] as String?),
      civilId: d['civilId'] as String?,
      civilCountry: CivilCountry.fromCode(d['civilCountry'] as String?),
      phone: d['phone'] as String?,
      hasOwnPhone: d['hasOwnPhone'] as bool?,
      birthDate: _date(d['birthDate']),
      gender: _gender(d['gender']),
    );
  }

  static DateTime? _date(Object? v) => DateTime.tryParse('$v');

  static Gender? _gender(Object? v) => switch (v) {
    'male' => Gender.male,
    'female' => Gender.female,
    _ => null,
  };
}
