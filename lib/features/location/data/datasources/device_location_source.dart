import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// Thrown by [DeviceLocationSource]; the repository maps these to failures.
class LocationPermissionException implements Exception {
  const LocationPermissionException({this.permanently = false});
  final bool permanently;
}

class LocationServiceOffException implements Exception {
  const LocationServiceOffException();
}

class LocationUnavailableException implements Exception {
  const LocationUnavailableException();
}

/// The phone's GPS. The only file that imports `geolocator`.
abstract interface class DeviceLocationSource {
  Future<({double lat, double lng})> current();
}

class GeolocatorLocationSource implements DeviceLocationSource {
  @override
  Future<({double lat, double lng})> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationServiceOffException();
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationPermissionException(permanently: true);
    }
    if (permission == LocationPermission.denied) {
      throw const LocationPermissionException();
    }
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );
      return (lat: pos.latitude, lng: pos.longitude);
    } on TimeoutException {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) return (lat: last.latitude, lng: last.longitude);
      throw const LocationUnavailableException();
    } catch (_) {
      throw const LocationUnavailableException();
    }
  }
}
