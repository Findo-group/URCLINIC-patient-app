import 'package:equatable/equatable.dart';

class GeoPoint extends Equatable {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [latitude, longitude];
}

/// Why the device's place could not be read.
enum LocationIssue {
  /// The permission was refused.
  denied,

  /// Location is turned off on the device.
  disabled,

  /// No answer (no signal, timeout).
  unavailable,
}

class LocationException implements Exception {
  const LocationException(this.issue);

  final LocationIssue issue;

  @override
  String toString() => 'LocationException(${issue.name})';
}
