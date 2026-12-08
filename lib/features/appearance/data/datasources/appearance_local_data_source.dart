import 'package:rasa/core/services/pref_utils.dart';
import 'package:rasa/core/utils/string_constants.dart';

import '../../domain/entities/app_appearance.dart';

/// The app's look, kept on this phone only (`PrefUtils`
/// `StringConstants.appAppearance`). Dark until the user picks one.
abstract interface class AppearanceLocalDataSource {
  AppAppearance read();

  /// False when the phone could not save it.
  Future<bool> save(AppAppearance appearance);
}

class AppearanceLocalDataSourceImpl implements AppearanceLocalDataSource {
  AppearanceLocalDataSourceImpl({required PrefUtils prefs}) : _prefs = prefs;

  final PrefUtils _prefs;

  @override
  AppAppearance read() => AppAppearance.fromCode(
    _prefs.getString(key: StringConstants.appAppearance),
  );

  @override
  Future<bool> save(AppAppearance appearance) => _prefs.setString(
    key: StringConstants.appAppearance,
    value: appearance.code,
  );
}
