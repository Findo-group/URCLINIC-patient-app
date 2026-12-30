import '../mock/mock_data.dart';
import '../models/patient.dart';
import '../models/verification_challenge.dart';

abstract interface class ProfileRepository {
  Future<UserProfile> profile();

  /// Edits the account holder (PUT /me) and returns the saved profile. Phone
  /// and email are not sent: they change only through the code routes below.
  /// The civil ID and address are sent only when [sendCivil] / [sendAddress]
  /// (the server accepts them after round 3, items 3 and 4).
  Future<UserProfile> updateProfile(
    UserProfile profile, {
    bool sendCivil = false,
    bool sendAddress = false,
  });

  /// New phone: the code goes to the account email (round 4, item 2).
  Future<VerificationChallenge> requestPhoneChange(String phone);
  Future<VerificationChallenge> resendPhoneCode(String challenge);
  Future<void> verifyPhoneChange(String challenge, String code);

  /// New email: the code goes to the account phone (round 4, item 3).
  Future<VerificationChallenge> requestEmailChange(String email);
  Future<VerificationChallenge> resendEmailCode(String challenge);
  Future<void> verifyEmailChange(String email, String challenge, String code);

  /// Sends the verification link to the current email.
  Future<void> sendEmailVerification();

  /// Saves the account language (PUT /me/preferences).
  Future<void> updateLocale(String code);

  /// Saves the notifications switch (PUT /me/preferences).
  Future<void> updateNotifications(bool on);
  Future<List<Dependant>> dependants();
  Future<Dependant> dependant(String id);

  /// Adds a dependant and returns it with its new id (POST /dependants).
  Future<Dependant> addDependant(DependantInput input);

  /// Edits a dependant (PUT /dependants/{id}).
  Future<Dependant> updateDependant(String id, DependantInput input);

  /// The medical questions with the account's answers (GET /medical-questions
  /// and GET /medical-file), in [lang].
  Future<MedicalProfile> medical(String lang);

  /// Saves the answers (PUT /medical-file replaces them all).
  Future<void> saveMedical(List<MedicalQuestion> questions);

  /// Mock files a picker returns (X2) for the patient form (H5).
  List<String> pickedPatientFiles();
  Future<int> deletionDaysLeft();

  Future<void> requestDeletion();
  Future<void> restoreAccount();
}

class MockProfileRepository implements ProfileRepository {
  final _dependants = [...MockData.dependants];
  UserProfile _user = MockData.user;

  @override
  Future<UserProfile> profile() async => _user;

  @override
  Future<UserProfile> updateProfile(
    UserProfile profile, {
    bool sendCivil = false,
    bool sendAddress = false,
  }) async => _user = profile;

  static const _mockChallenge = VerificationChallenge(
    challenge: 'mock',
    expiresIn: 600,
    channel: 'email',
  );

  @override
  Future<VerificationChallenge> requestPhoneChange(String phone) async =>
      _mockChallenge;

  @override
  Future<VerificationChallenge> resendPhoneCode(String challenge) async =>
      _mockChallenge;

  @override
  Future<void> verifyPhoneChange(String challenge, String code) async {}

  @override
  Future<VerificationChallenge> requestEmailChange(String email) async =>
      _mockChallenge;

  @override
  Future<VerificationChallenge> resendEmailCode(String challenge) async =>
      _mockChallenge;

  @override
  Future<void> verifyEmailChange(
    String email,
    String challenge,
    String code,
  ) async {}

  @override
  Future<void> sendEmailVerification() async {}

  @override
  Future<void> updateLocale(String code) async {}

  @override
  Future<void> updateNotifications(bool on) async {}

  @override
  Future<List<Dependant>> dependants() async => List.unmodifiable(_dependants);

  @override
  Future<Dependant> addDependant(DependantInput input) async {
    final d = _fromInput('dep${_dependants.length + 1}', input);
    _dependants.add(d);
    return d;
  }

  @override
  Future<Dependant> updateDependant(String id, DependantInput input) async {
    final d = _fromInput(id, input);
    final i = _dependants.indexWhere((e) => e.id == id);
    if (i >= 0) _dependants[i] = d;
    return d;
  }

  static Dependant _fromInput(String id, DependantInput i) => Dependant(
    id: id,
    firstName: i.firstName,
    secondName: i.secondName ?? '',
    lastName: i.lastName ?? '',
    relationship: i.relationship,
    civilId: i.civilId,
    civilCountry: i.civilCountry,
    birthDate: i.birthDate,
    gender: i.gender,
    phone: i.phone,
  );

  /// The demo opens the first dependant's data from every row (H6).
  @override
  Future<Dependant> dependant(String id) async => MockData.dependants.first;

  List<MedicalQuestion> _questions = [...MockData.medical.questions];

  @override
  Future<MedicalProfile> medical(String lang) async =>
      MedicalProfile(questions: _questions);

  @override
  Future<void> saveMedical(List<MedicalQuestion> questions) async =>
      _questions = [...questions];

  @override
  List<String> pickedPatientFiles() => MockData.patientFiles;

  @override
  Future<int> deletionDaysLeft() async => MockData.deletionDaysLeft;

  @override
  Future<void> requestDeletion() async {}

  @override
  Future<void> restoreAccount() async {}
}
