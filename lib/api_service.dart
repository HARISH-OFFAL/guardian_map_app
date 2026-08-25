import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  // ============================================================
  // BASE URL
  // ============================================================

  static const String baseUrl = 'http://127.0.0.1:8000';

  // Main API v1
  static const String apiBaseUrl = '$baseUrl/api/v1';

  // ============================================================
  // HEADERS
  // ============================================================

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static const Map<String, String> _getHeaders = {
    'Accept': 'application/json',
  };

  // ============================================================
  // HEALTH CHECK
  // GET /health
  // ============================================================

  static Future<Map<String, dynamic>> healthCheck() async {
    final response = await http.get(
      Uri.parse('$baseUrl/health'),
      headers: _getHeaders,
    );

    if (response.statusCode == 200) {
      return _decodeResponse(response.body);
    }

    throw Exception(
      'Health check failed: '
      '${response.statusCode} - ${response.body}',
    );
  }

  // ============================================================
  // SEARCH LOCATION
  // POST /api/v1/routes/search-location
  // ============================================================

  static Future<Map<String, dynamic>> searchLocation(
    String place,
  ) async {
    final query = place.trim();

    if (query.isEmpty) {
      throw Exception('Please enter a location.');
    }

    final response = await http.post(
      Uri.parse('$apiBaseUrl/routes/search-location'),
      headers: _headers,
      body: jsonEncode({
        'place': query,
      }),
    );

    if (response.statusCode == 200) {
      return _decodeResponse(response.body);
    }

    throw Exception(
      'Location search failed: '
      '${response.statusCode} - ${response.body}',
    );
  }

  // ============================================================
  // SAFEST ROUTE
  // POST /api/v1/routes/safest-route
  // ============================================================
  //
  // Existing HomePage can continue using:
  //
  // ApiService.getSafestRoute(
  //   startLat,
  //   startLon,
  //   endLat,
  //   endLon,
  // );
  //
  // ============================================================

  static Future<Map<String, dynamic>> getSafestRoute(
    double startLat,
    double startLon,
    double endLat,
    double endLon, {
    String mode = 'walk',
  }) async {
    final response = await http.post(
      Uri.parse('$apiBaseUrl/routes/safest-route'),
      headers: _headers,
      body: jsonEncode({
        'start_lat': startLat,
        'start_lon': startLon,
        'end_lat': endLat,
        'end_lon': endLon,
        'mode': mode,
      }),
    );

    if (response.statusCode == 200) {
      return _decodeResponse(response.body);
    }

    throw Exception(
      'Safest route failed: '
      '${response.statusCode} - ${response.body}',
    );
  }

  // ============================================================
  // NEARBY MARKERS
  // GET /api/v1/routes/nearby-markers
  // ============================================================

  static Future<Map<String, dynamic>> getNearbyMarkers() async {
    final response = await http.get(
      Uri.parse('$apiBaseUrl/routes/nearby-markers'),
      headers: _getHeaders,
    );

    if (response.statusCode == 200) {
      return _decodeResponse(response.body);
    }

    throw Exception(
      'Nearby markers failed: '
      '${response.statusCode} - ${response.body}',
    );
  }

  // ============================================================
  // SAFETY SCORE
  // POST /api/v1/safety/score
  // ============================================================

  static Future<Map<String, dynamic>> getSafetyScore({
    required double latitude,
    required double longitude,
    int radiusMeters = 100,
  }) async {
    final response = await http.post(
      Uri.parse('$apiBaseUrl/safety/score'),
      headers: _headers,
      body: jsonEncode({
        'lat': latitude,
        'lng': longitude,
        'radius_m': radiusMeters,
      }),
    );

    if (response.statusCode == 200) {
      return _decodeResponse(response.body);
    }

    throw Exception(
      'Safety score failed: '
      '${response.statusCode} - ${response.body}',
    );
  }

  // ============================================================
  // AI SAFETY PREDICTION
  // POST /api/v1/ai/ai/predict
  // ============================================================

  static Future<Map<String, dynamic>> getAiSafetyPrediction({
    required String roadType,
    required double maxSpeed,
    required double lightCount,
    required double policeDistance,
    required double hospitalDistance,
    required double busstopDistance,
    required double shopDistance,
    required double restaurantDistance,
    required double crimeScore,
    required double crimeDistance,
  }) async {
    final response = await http.post(
      Uri.parse('$apiBaseUrl/ai/ai/predict'),
      headers: _headers,
      body: jsonEncode({
        'fclass': roadType,
        'maxspeed': maxSpeed,
        'light_count': lightCount,
        'police_distance': policeDistance,
        'hospital_distance': hospitalDistance,
        'busstop_distance': busstopDistance,
        'shop_distance': shopDistance,
        'restaurant_distance': restaurantDistance,
        'crime_score': crimeScore,
        'crime_distance': crimeDistance,
      }),
    );

    if (response.statusCode == 200) {
      return _decodeResponse(response.body);
    }

    throw Exception(
      'AI safety prediction failed: '
      '${response.statusCode} - ${response.body}',
    );
  }

  // ============================================================
  // SOS TRIGGER
  // POST /api/v1/sos/trigger
  // ============================================================

  static Future<Map<String, dynamic>> triggerSOS({
    required double latitude,
    required double longitude,
  }) async {
    final response = await http.post(
      Uri.parse('$apiBaseUrl/sos/trigger'),
      headers: _headers,
      body: jsonEncode({
        'lat': latitude,
        'lng': longitude,
      }),
    );

    if (response.statusCode == 200) {
      return _decodeResponse(response.body);
    }

    throw Exception(
      'SOS trigger failed: '
      '${response.statusCode} - ${response.body}',
    );
  }

  // ============================================================
  // NEAREST HELP
  // GET /api/v1/sos/nearest-help/{lat}/{lng}
  // ============================================================

  static Future<Map<String, dynamic>> getNearestHelp({
    required double latitude,
    required double longitude,
  }) async {
    final response = await http.get(
      Uri.parse(
        '$apiBaseUrl/sos/nearest-help/$latitude/$longitude',
      ),
      headers: _getHeaders,
    );

    if (response.statusCode == 200) {
      return _decodeResponse(response.body);
    }

    throw Exception(
      'Nearest help failed: '
      '${response.statusCode} - ${response.body}',
    );
  }

  // ============================================================
  // COMMON RESPONSE DECODER
  // ============================================================

  static Map<String, dynamic> _decodeResponse(String body) {
    try {
      final decoded = jsonDecode(body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      throw Exception('Unexpected response format.');
    } catch (e) {
      throw Exception(
        'Invalid server response: $e',
      );
    }
  }
}