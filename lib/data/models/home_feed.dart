import 'package:equatable/equatable.dart';

import 'appointment.dart';
import 'clinic.dart';
import 'doctor.dart';
import 'filter_options.dart';
import 'offer.dart';

export 'doctor.dart' show DoctorGender;
export 'filter_options.dart';

class HomeBanner extends Equatable {
  const HomeBanner({
    required this.clinicId,
    required this.clinicLabel,
    this.text,
    this.imageUrl,
  });

  final String clinicId;
  final String clinicLabel;

  /// Null = image placeholder banner.
  final String? text;
  final String? imageUrl;

  @override
  List<Object?> get props => [clinicId, text, imageUrl];
}

class HomeFeed extends Equatable {
  const HomeFeed({
    required this.greeting,
    required this.firstName,
    required this.hasUnreadNotifications,
    this.nextAppointment,
    this.banners = const [],
    this.offers = const [],
    this.clinics = const [],
  });

  /// "مساء الخير"
  final String greeting;
  final String firstName;
  final bool hasUnreadNotifications;
  final Appointment? nextAppointment;
  final List<HomeBanner> banners;
  final List<Offer> offers;
  final List<Clinic> clinics;

  /// The list after a new filter, sort or page.
  HomeFeed withClinics(List<Clinic> clinics) => HomeFeed(
    greeting: greeting,
    firstName: firstName,
    hasUnreadNotifications: hasUnreadNotifications,
    nextAppointment: nextAppointment,
    banners: banners,
    offers: offers,
    clinics: clinics,
  );

  HomeFeed withUnread(bool unread) => HomeFeed(
    greeting: greeting,
    firstName: firstName,
    hasUnreadNotifications: unread,
    nextAppointment: nextAppointment,
    banners: banners,
    offers: offers,
    clinics: clinics,
  );

  /// [nextAppointment] is null when the user has none or it failed to load.
  HomeFeed withRemote({
    required Appointment? nextAppointment,
    required List<HomeBanner> banners,
    required List<Offer> offers,
    required List<Clinic> clinics,
  }) => HomeFeed(
    greeting: greeting,
    firstName: firstName,
    hasUnreadNotifications: hasUnreadNotifications,
    nextAppointment: nextAppointment,
    banners: banners,
    offers: offers,
    clinics: clinics,
  );

  @override
  List<Object?> get props => [
    greeting,
    firstName,
    hasUnreadNotifications,
    nextAppointment,
    banners,
    offers,
    clinics,
  ];
}

enum SearchResultType { doctor, clinic, specialty, service }

class SearchResult extends Equatable {
  const SearchResult({
    required this.type,
    required this.title,
    this.subtitle,
    this.targetId,
    this.clinicId,
    this.clinicLabel,
    this.departmentId,
    this.departmentName,
    this.imageUrl,
    this.choice,
    this.branchCount = 1,
  });

  final SearchResultType type;
  final String title;

  /// A ready-made second line (the mock). The API results leave it null and
  /// the view builds it from [clinicLabel] and [departmentName].
  final String? subtitle;

  /// Doctor id for a doctor, clinic id for a clinic.
  final String? targetId;

  /// The clinic (branch) the result belongs to, its label, and (specialty
  /// and service results) the department it points to.
  final String? clinicId;
  final String? clinicLabel;
  final String? departmentId;
  final String? departmentName;

  /// Doctor photo or clinic logo (API only; null = placeholder).
  final String? imageUrl;

  /// A speciality or service as a filter choice, and how many branches have
  /// it. With several, tapping it lists those clinics.
  final FilterChoice? choice;
  final int branchCount;

  @override
  List<Object?> get props => [
    type,
    title,
    subtitle,
    targetId,
    clinicId,
    departmentId,
    choice,
    branchCount,
  ];
}

/// One page of search results; [total] counts the matches of every page.
typedef SearchPage = ({List<SearchResult> items, int total});

/// C2 search filter.
class SearchFilter extends Equatable {
  const SearchFilter({
    this.specialties = const {},
    this.clinics = const {},
    this.services = const {},
    this.insurers = const {},
    this.anyInsurance = false,
    this.gender,
    this.emergency = false,
    this.discounts = false,
  });

  final Set<FilterChoice> specialties;
  final Set<FilterChoice> clinics;
  final Set<FilterChoice> services;
  final Set<FilterChoice> insurers;

  /// Insurance "الكل": every branch that accepts any insurance (the server
  /// takes `hasInsurance=true`, F4). Chosen companies replace it.
  final bool anyInsurance;
  final DoctorGender? gender;
  final bool emergency;
  final bool discounts;

  /// Number of choices, for "فلتر (n)".
  int get count =>
      specialties.length +
      clinics.length +
      services.length +
      insurers.length +
      (anyInsurance ? 1 : 0) +
      (gender == null ? 0 : 1) +
      (emergency ? 1 : 0) +
      (discounts ? 1 : 0);

  bool get isEmpty => count == 0;

  SearchFilter copyWith({
    Set<FilterChoice>? specialties,
    Set<FilterChoice>? clinics,
    Set<FilterChoice>? services,
    Set<FilterChoice>? insurers,
    bool? anyInsurance,
    DoctorGender? Function()? gender,
    bool? emergency,
    bool? discounts,
  }) => SearchFilter(
    specialties: specialties ?? this.specialties,
    clinics: clinics ?? this.clinics,
    services: services ?? this.services,
    insurers: insurers ?? this.insurers,
    anyInsurance: anyInsurance ?? this.anyInsurance,
    gender: gender != null ? gender() : this.gender,
    emergency: emergency ?? this.emergency,
    discounts: discounts ?? this.discounts,
  );

  @override
  List<Object?> get props => [
    specialties,
    clinics,
    services,
    insurers,
    anyInsurance,
    gender,
    emergency,
    discounts,
  ];
}

/// Option lists of the C2 filter accordions.
class SearchFilterOptions {
  const SearchFilterOptions({
    required this.specialties,
    required this.clinics,
    required this.services,
    required this.insurers,
  });

  final List<FilterChoice> specialties;
  final List<FilterChoice> clinics;
  final List<FilterChoice> services;
  final List<FilterChoice> insurers;
}
