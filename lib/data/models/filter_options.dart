import 'package:equatable/equatable.dart';

/// One choice of a filter sheet: the name on screen and the server ids it
/// stands for (a speciality has one id in each branch).
class FilterChoice extends Equatable {
  const FilterChoice(this.name, [this.ids = const []]);

  final String name;
  final List<int> ids;

  @override
  List<Object?> get props => [name, ids];
}

/// The ids of [choices] as a query value (`1,2,3`), or null when none.
String? choiceIds(Iterable<FilterChoice> choices) {
  final ids = [for (final c in choices) ...c.ids];
  return ids.isEmpty ? null : ids.join(',');
}

/// The choices of a filter sheet, each list sorted by name.
class FilterOptions extends Equatable {
  const FilterOptions({
    this.clinics = const [],
    this.specialities = const [],
    this.services = const [],
  });

  final List<FilterChoice> clinics;
  final List<FilterChoice> specialities;
  final List<FilterChoice> services;

  @override
  List<Object?> get props => [clinics, specialities, services];
}
