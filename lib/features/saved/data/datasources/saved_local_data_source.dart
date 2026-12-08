import 'dart:convert';

import 'package:rasa/core/services/pref_utils.dart';
import 'package:rasa/core/utils/string_constants.dart';

import '../models/saved_place_model.dart';

/// The only reader and writer of the saved and recent lists (`PrefUtils`).
abstract interface class SavedLocalDataSource {
  List<SavedPlaceModel> saved();
  List<SavedPlaceModel> recent();
  Future<bool> writeSaved(List<SavedPlaceModel> places);
  Future<bool> writeRecent(List<SavedPlaceModel> places);

  /// Deletes both lists; run on sign-out.
  Future<void> clearAll();
}

class SavedLocalDataSourceImpl implements SavedLocalDataSource {
  SavedLocalDataSourceImpl({required PrefUtils prefs}) : _prefs = prefs;

  final PrefUtils _prefs;

  @override
  List<SavedPlaceModel> saved() => _read(StringConstants.savedPlaces);

  @override
  List<SavedPlaceModel> recent() => _read(StringConstants.recentPlaces);

  @override
  Future<bool> writeSaved(List<SavedPlaceModel> places) =>
      _write(StringConstants.savedPlaces, places);

  @override
  Future<bool> writeRecent(List<SavedPlaceModel> places) =>
      _write(StringConstants.recentPlaces, places);

  @override
  Future<void> clearAll() async {
    await _prefs.remove(key: StringConstants.savedPlaces);
    await _prefs.remove(key: StringConstants.recentPlaces);
  }

  /// A damaged list reads as empty rather than breaking the app.
  List<SavedPlaceModel> _read(String key) {
    final raw = _prefs.getJsonString(key: key);
    if (raw == null) return [];
    try {
      return [
        for (final row in (jsonDecode(raw) as List).whereType<Map>())
          SavedPlaceModel.fromJson(Map<String, dynamic>.from(row)),
      ].where((p) => p.isValid).toList();
    } on Object {
      return [];
    }
  }

  Future<bool> _write(String key, List<SavedPlaceModel> places) =>
      _prefs.setJsonString(
        key: key,
        jsonValue: jsonEncode([for (final p in places) p.toJson()]),
      );
}
