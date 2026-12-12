import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Typed access to values from the `.env` file.
///
/// Call [Env.load] once at startup before reading any value.
abstract final class Env {
  static const String _fileName = '.env';

  static Future<void> load() => dotenv.load(fileName: _fileName);

  /// The base URL of the app's main backend (`ApiHost`'s first value).
  static String get baseUrl => _require('BASE_URL');

  /// Where the privacy policy and terms are published, e.g.
  /// `https://…/legal`. Null until they are; the app then shows no links.
  static String? get legalUrl => _optional('LEGAL_URL');

  /// Where "Get the app" leads: the server's `/get` link, which sends each
  /// phone to the app's download. The QR code `AppAssets.getAppQr` encodes the
  /// same link. Null hides the button and the code.
  static String? get appDownloadUrl => _optional('APP_DOWNLOAD_URL');

  /// The Firebase Android app (push and usage statistics). Any of them
  /// missing keeps both off.
  static String? get firebaseApiKey => _optional('FIREBASE_API_KEY');
  static String? get firebaseAppId => _optional('FIREBASE_APP_ID');
  static String? get firebaseProjectId => _optional('FIREBASE_PROJECT_ID');
  static String? get firebaseSenderId => _optional('FIREBASE_SENDER_ID');

  static String? _optional(String key) {
    if (!dotenv.isInitialized) return null;
    final value = dotenv.maybeGet(key)?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  static String _require(String key) {
    final value = dotenv.maybeGet(key);
    if (value == null || value.isEmpty) {
      throw StateError('Missing $key in $_fileName (see .env.example).');
    }
    return value;
  }
}
