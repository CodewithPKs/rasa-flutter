import 'dart:convert';

import 'package:rasa/core/services/pref_utils.dart';

import '../../domain/entities/user_location.dart';

/// Device copy of the browsing location (survives restarts; not a secret).
abstract interface class LocationLocalDataSource {
  UserLocation? read();
  Future<void> write(UserLocation location);
}

class LocationLocalDataSourceImpl implements LocationLocalDataSource {
  LocationLocalDataSourceImpl({required PrefUtils prefs}) : _prefs = prefs;
  final PrefUtils _prefs;

  static const String _key = 'location.selected';

  @override
  UserLocation? read() {
    final raw = _prefs.getJsonString(key: _key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return UserLocation(
        city: (j['city'] ?? '').toString(),
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
        source: j['source'] == 'gps'
            ? LocationSource.gps
            : LocationSource.manual,
        outsideCoverage: j['outsideCoverage'] == true,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(UserLocation l) => _prefs.setJsonString(
    key: _key,
    jsonValue: jsonEncode({
      'city': l.city,
      'lat': l.lat,
      'lng': l.lng,
      'source': l.source == LocationSource.gps ? 'gps' : 'manual',
      'outsideCoverage': l.outsideCoverage,
    }),
  );
}
