import 'package:geolocator/geolocator.dart';

import '../models/geo_point.dart';

abstract interface class LocationSource {
  /// Where the device is, asking for the permission when needed. Throws
  /// [LocationException].
  Future<GeoPoint> current();
}

class DeviceLocationSource implements LocationSource {
  const DeviceLocationSource();

  @override
  Future<GeoPoint> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException(LocationIssue.disabled);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const LocationException(LocationIssue.denied);
    }
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return GeoPoint(p.latitude, p.longitude);
    } catch (_) {
      throw const LocationException(LocationIssue.unavailable);
    }
  }
}
