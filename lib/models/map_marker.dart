import 'package:latlong2/latlong.dart';

class MapMarker {
  final String title;
  final String type;
  final LatLng position;

  MapMarker({
    required this.title,
    required this.type,
    required this.position,
  });

  factory MapMarker.fromJson(
    Map<String, dynamic> json,
    String markerType,
  ) {
    return MapMarker(
      title: json["name"] ?? markerType,
      type: markerType,
      position: LatLng(
        (json["lat"] as num).toDouble(),
        (json["lon"] as num).toDouble(),
      ),
    );
  }
}