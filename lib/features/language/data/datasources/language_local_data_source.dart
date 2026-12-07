import 'package:rasa/core/l10n/app_language.dart';
import 'package:rasa/core/services/pref_utils.dart';
import 'package:rasa/core/utils/string_constants.dart';

/// The app language, kept on this phone only (`PrefUtils`
/// `StringConstants.appLanguage`). English until the user picks another.
abstract class LanguageLocalDataSource {
  AppLanguage read();

  /// False when the phone could not save it.
  Future<bool> save(AppLanguage language);
}

class LanguageLocalDataSourceImpl implements LanguageLocalDataSource {
  LanguageLocalDataSourceImpl({required PrefUtils prefs}) : _prefs = prefs;

  final PrefUtils _prefs;

  @override
  AppLanguage read() =>
      AppLanguage.fromCode(_prefs.getString(key: StringConstants.appLanguage));

  @override
  Future<bool> save(AppLanguage language) =>
      _prefs.setString(key: StringConstants.appLanguage, value: language.code);
}
