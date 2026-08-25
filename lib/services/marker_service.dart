import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../api_service.dart';

class MarkerService {
  static Future<List<Marker>> loadMarkers() async {
    // Police / Hospital / Streetlight markers removed on purpose.
    // If you ever want to bring them back, restore the old logic
    // that called ApiService.getNearbyMarkers() and _buildMarkers().
    return <Marker>[];
  }
}