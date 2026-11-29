import 'dart:convert';

import 'package:rasa/core/services/pref_utils.dart';
import 'package:rasa/core/services/secure_storage/secure_storage.dart';
import 'package:rasa/core/utils/string_constants.dart';

import '../models/auth_session_model.dart';
import '../models/auth_user_model.dart';

/// The only place that reads or writes the session. Tokens are secrets and go
/// in [SecureStorage]; the user profile is non-secret and goes in [PrefUtils].
abstract interface class AuthLocalDataSource {
  Future<void> saveSession(AuthSessionModel session);
  Future<String?> readAccessToken();
  Future<AuthUserModel?> readUser();
  Future<void> clear();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl({
    required SecureStorage secureStorage,
    required PrefUtils prefs,
  }) : _secure = secureStorage,
       _prefs = prefs;

  final SecureStorage _secure;
  final PrefUtils _prefs;

  static const String _refreshKey = StringConstants.appRefreshToken;
  static const String _userKey = 'auth.user';

  @override
  Future<void> saveSession(AuthSessionModel session) async {
    await _secure.write(StringConstants.appAuthToken, session.accessToken);
    await _secure.write(_refreshKey, session.refreshToken);
    await _prefs.setJsonString(
      key: _userKey,
      jsonValue: jsonEncode(session.user.toJson()),
    );
  }

  @override
  Future<String?> readAccessToken() {
    return _secure.read(StringConstants.appAuthToken);
  }

  @override
  Future<AuthUserModel?> readUser() async {
    final raw = _prefs.getJsonString(key: _userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return AuthUserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clear() async {
    await _secure.delete(StringConstants.appAuthToken);
    await _secure.delete(_refreshKey);
    await _prefs.remove(key: _userKey);
  }
}
