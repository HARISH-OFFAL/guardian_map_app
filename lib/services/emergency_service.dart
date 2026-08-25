import 'dart:io';

import 'package:latlong2/latlong.dart';

import 'location_service.dart';

class EmergencyService {
  static const String emergencyNumber = '112';

  static Uri emergencyUri({String? number}) {
    return Uri(
      scheme: 'tel',
      path: number ?? emergencyNumber,
    );
  }

  static Future<LatLng?> prepareLiveLocation() async {
    final position = await LocationService.getCurrentPosition();
    if (position == null) {
      return null;
    }

    return LatLng(position.latitude, position.longitude);
  }

  static Future<bool> callEmergency({String? number}) async {
    final uri = emergencyUri(number: number).toString();

    try {
      if (Platform.isWindows) {
        final result = await Process.run('cmd', ['/c', 'start', '', uri]);
        return result.exitCode == 0;
      }

      if (Platform.isMacOS) {
        final result = await Process.run('open', [uri]);
        return result.exitCode == 0;
      }

      if (Platform.isLinux) {
        final result = await Process.run('xdg-open', [uri]);
        return result.exitCode == 0;
      }
    } catch (_) {
      return false;
    }

    return false;
  }

  static String formatLiveLocation(LatLng? location) {
    if (location == null) {
      return 'Live location pending';
    }

    return 'Live location ready: '
        '${location.latitude.toStringAsFixed(5)}, '
        '${location.longitude.toStringAsFixed(5)}';
  }
}
