import 'package:equatable/equatable.dart';

/// One published branch on the map (`GET /map`).
class MapBranch extends Equatable {
  const MapBranch({
    required this.id,
    required this.label,
    this.area,
    this.mapsUrl,
    this.latitude,
    this.longitude,
  });

  /// The branch id: the clinic page is opened with it.
  final String id;

  /// "عيادة تجريبية ١ – فرع السالمية"
  final String label;

  /// "السالمية"
  final String? area;

  /// Google Maps link of the branch.
  final String? mapsUrl;

  /// Null when the saved link has no coordinates (a shortened link): the
  /// branch has no pin, but its [mapsUrl] still opens.
  final double? latitude;
  final double? longitude;

  bool get hasLocation => latitude != null && longitude != null;

  @override
  List<Object?> get props => [id, label, area, mapsUrl, latitude, longitude];
}
