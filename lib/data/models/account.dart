import 'package:equatable/equatable.dart';

class Account extends Equatable {
  const Account({
    required this.id,
    required this.firstName,
    required this.middleName,
    required this.familyName,
    required this.email,
    required this.phone,
    required this.emailVerified,
    this.hasPassword = true,
    this.signInProviders = const [],
  });

  final int id;
  final String firstName, middleName, familyName, email, phone;
  final bool emailVerified;

  /// False for an account made with Google / Apple that never set a password.
  final bool hasPassword;

  /// Linked providers: 'google' and / or 'apple'.
  final List<String> signInProviders;

  Account withPassword() => Account(
    id: id,
    firstName: firstName,
    middleName: middleName,
    familyName: familyName,
    email: email,
    phone: phone,
    emailVerified: emailVerified,
    hasPassword: true,
    signInProviders: signInProviders,
  );

  @override
  List<Object?> get props => [
    id,
    firstName,
    middleName,
    familyName,
    email,
    phone,
    emailVerified,
    hasPassword,
    signInProviders,
  ];
}
