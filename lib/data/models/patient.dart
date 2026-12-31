import 'package:equatable/equatable.dart';

import 'civil_country.dart';

enum Gender { male, female }

/// How a dependant is related to the account holder (API `relationship`).
///
/// The form offers the nine [choices] (round 3, item 5). The last four are
/// the old values: the server may still send them for existing dependants
/// until it converts them, so they are read and shown but not offered.
enum Relationship {
  husband,
  wife,
  mother,
  father,
  children,
  grandchildren,
  siblings,
  grandparents,
  helper,
  parent,
  sibling,
  child,
  other;

  /// What the add / edit form lets the user pick.
  static const choices = [
    husband,
    wife,
    mother,
    father,
    children,
    grandchildren,
    siblings,
    grandparents,
    helper,
  ];

  static Relationship fromCode(String? code) => values.firstWhere(
    (r) => r.name == code,
    orElse: () => Relationship.other,
  );
}

class UserProfile extends Equatable {
  const UserProfile({
    required this.firstName,
    required this.secondName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.birthDate,
    required this.gender,
    this.unreadNotifications = 0,
    this.locale = 'ar',
    this.notificationsOn = true,
    this.civilId = '',
    this.civilCountry = CivilCountry.kw,
    this.address = '',
    this.emailVerified = true,
  });

  final String firstName;
  final String secondName;
  final String lastName;
  final String email;

  /// Local number without +965, e.g. "5555 0123".
  final String phone;
  final DateTime birthDate;
  final Gender gender;
  final int unreadNotifications;

  /// Language saved on the server (API `locale`): 'ar' or 'en'.
  final String locale;

  /// Notifications switch saved on the server (API `notificationsOn`).
  final bool notificationsOn;

  /// API `civilId` and `civilCountry` (the country needs round 3, item 2).
  final String civilId;
  final CivilCountry civilCountry;

  /// API `address` (needs round 3, item 4). Empty when not set.
  final String address;

  /// API `emailVerified`: false shows "Not verified · Verify now".
  final bool emailVerified;

  UserProfile copyWith({
    String? firstName,
    String? secondName,
    String? lastName,
    String? email,
    String? phone,
    DateTime? birthDate,
    Gender? gender,
    int? unreadNotifications,
    String? locale,
    bool? notificationsOn,
    String? civilId,
    CivilCountry? civilCountry,
    String? address,
    bool? emailVerified,
  }) => UserProfile(
    firstName: firstName ?? this.firstName,
    secondName: secondName ?? this.secondName,
    lastName: lastName ?? this.lastName,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    birthDate: birthDate ?? this.birthDate,
    gender: gender ?? this.gender,
    unreadNotifications: unreadNotifications ?? this.unreadNotifications,
    locale: locale ?? this.locale,
    notificationsOn: notificationsOn ?? this.notificationsOn,
    civilId: civilId ?? this.civilId,
    civilCountry: civilCountry ?? this.civilCountry,
    address: address ?? this.address,
    emailVerified: emailVerified ?? this.emailVerified,
  );

  /// "مريم تجريبي"
  String get displayName => '$firstName $lastName';

  @override
  List<Object?> get props => [
    firstName,
    secondName,
    lastName,
    email,
    phone,
    birthDate,
    gender,
    unreadNotifications,
    locale,
    notificationsOn,
    civilId,
    civilCountry,
    address,
    emailVerified,
  ];
}

class Dependant extends Equatable {
  const Dependant({
    required this.id,
    required this.firstName,
    required this.secondName,
    required this.lastName,
    required this.relationship,
    this.civilId,
    this.civilCountry,
    this.birthDate,
    this.gender,
    this.phone,
    this.hasOwnPhone,
  });

  final String id;
  final String firstName;

  /// Second and family names are optional (round 3, item 6): may be empty.
  final String secondName;
  final String lastName;

  final Relationship relationship;
  final String? civilId;
  final CivilCountry? civilCountry;
  final DateTime? birthDate;
  final Gender? gender;

  /// The dependant's number, or the account holder's when they have none.
  final String? phone;

  /// False when [phone] is the account holder's; null when the server does
  /// not say.
  final bool? hasOwnPhone;

  /// "مريض تابع تجريبي ١": the names that were filled, joined.
  String get displayName =>
      [firstName, secondName, lastName].where((n) => n.isNotEmpty).join(' ');

  @override
  List<Object?> get props => [
    id,
    firstName,
    secondName,
    lastName,
    relationship,
    civilId,
    civilCountry,
    birthDate,
    gender,
    phone,
    hasOwnPhone,
  ];
}

/// One yes / no question of the medical file (`GET /medical-questions`) and
/// the patient's answer (null = not answered yet).
class MedicalQuestion extends Equatable {
  const MedicalQuestion({required this.id, required this.text, this.answer});

  final int id;
  final String text;
  final bool? answer;

  MedicalQuestion withAnswer(bool value) =>
      MedicalQuestion(id: id, text: text, answer: value);

  @override
  List<Object?> get props => [id, text, answer];
}

class MedicalProfile extends Equatable {
  const MedicalProfile({required this.questions});

  final List<MedicalQuestion> questions;
  @override
  List<Object?> get props => [questions];
}

/// What the add / edit patient form sends (POST / PUT /dependants). Only the
/// first name, birth date, gender and relationship are required; the rest are
/// null when left empty and are then not sent (round 3, item 6).
class DependantInput extends Equatable {
  const DependantInput({
    required this.firstName,
    required this.birthDate,
    required this.gender,
    required this.relationship,
    this.secondName,
    this.lastName,
    this.civilId,
    this.civilCountry,
    this.phone,
  });

  final String firstName;
  final String? secondName;
  final String? lastName;

  /// Sent together with [civilCountry], and only when filled.
  final String? civilId;
  final CivilCountry? civilCountry;
  final DateTime birthDate;
  final Gender gender;
  final Relationship relationship;

  /// Local 8-digit number; when absent the server uses the account's phone.
  final String? phone;

  @override
  List<Object?> get props => [
    firstName,
    secondName,
    lastName,
    civilId,
    civilCountry,
    birthDate,
    gender,
    relationship,
    phone,
  ];
}
