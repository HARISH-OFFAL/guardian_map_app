import 'package:latlong2/latlong.dart';

class SafetyPoint {
  final LatLng point;
  final String level;

  SafetyPoint({
    required this.point,
    required this.level,
  });

  factory SafetyPoint.fromJson(Map<String, dynamic> json) {
    return SafetyPoint(
      point: LatLng(
        (json["lat"] as num).toDouble(),
        (json["lon"] as num).toDouble(),
      ),
      level: json["level"],
    );
  }
}