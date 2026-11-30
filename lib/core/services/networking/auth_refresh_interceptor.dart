import 'package:dio/dio.dart';
import 'package:rasa/core/services/secure_storage/secure_storage.dart';
import 'package:rasa/core/services/session_events.dart';
import 'package:rasa/core/utils/string_constants.dart';

/// Keeps a session alive across the short access-token lifetime.
///
/// On a 401 from the app's own API it refreshes the access token ONCE with the
/// saved refresh token and transparently retries the original request. It is a
/// [QueuedInterceptor], so parallel 401s (every tab loads at launch) are
/// handled one at a time: the first refreshes, the rest see the new token and
/// just retry — they never race the backend's refresh-token rotation.
///
/// Refresh + retry go through a separate plain [Dio] so a retry can never
/// re-enter this queue (which would deadlock). Auth endpoints are never
/// retried. If the refresh token is missing or rejected, [SessionEvents]
/// signals that the user must sign in again.
class AuthRefreshInterceptor extends QueuedInterceptor {
  AuthRefreshInterceptor({
    required SecureStorage storage,
    required BaseOptions baseOptions,
    SessionEvents? sessionEvents,
    Dio? plainDio,
  }) : _storage = storage,
       _events = sessionEvents,
       _plain = plainDio ?? Dio(baseOptions.copyWith());

  final SecureStorage _storage;
  final SessionEvents? _events;
  final Dio _plain;

  static const _retriedKey = 'rasa_auth_retried';

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final req = err.requestOptions;
    final isAuthEndpoint = req.path.contains('/auth/');
    if (err.response?.statusCode != 401 ||
        isAuthEndpoint ||
        req.extra[_retriedKey] == true) {
      return handler.next(err);
    }

    // Someone already refreshed while this request was in flight → just retry.
    final current = await _storage.read(StringConstants.appAuthToken);
    final sent = req.headers['Authorization']?.toString();
    if (current != null && current.isNotEmpty && sent != 'Bearer $current') {
      return _retry(req, current, handler, err);
    }

    final refresh = await _storage.read(StringConstants.appRefreshToken);
    if (refresh == null || refresh.isEmpty) {
      _events?.notifyExpired();
      return handler.next(err);
    }

    final String access;
    try {
      final res = await _plain.post<dynamic>(
        '/auth/refresh',
        data: {'refreshToken': refresh},
      );
      final body = res.data;
      final data = body is Map ? body['data'] : null;
      final fresh = data is Map ? data['accessToken']?.toString() : null;
      final rotated = data is Map ? data['refreshToken']?.toString() : null;
      if (fresh == null || fresh.isEmpty) return handler.next(err);
      await _storage.write(StringConstants.appAuthToken, fresh);
      if (rotated != null && rotated.isNotEmpty) {
        await _storage.write(StringConstants.appRefreshToken, rotated);
      }
      access = fresh;
    } on DioException catch (e) {
      // Only the server saying "this session is over" signs the user out.
      // Offline, a timeout or a server restart keeps the session: the screen
      // shows its own error and the next call tries the refresh again.
      final status = e.response?.statusCode;
      if (status == 401 || status == 403) _events?.notifyExpired();
      return handler.next(err);
    } catch (_) {
      return handler.next(err);
    }
    return _retry(req, access, handler, err);
  }

  Future<void> _retry(
    RequestOptions req,
    String token,
    ErrorInterceptorHandler handler,
    DioException original,
  ) async {
    final headers = Map<String, dynamic>.from(req.headers)
      ..remove(Headers.contentTypeHeader)
      ..['Authorization'] = 'Bearer $token';
    try {
      final response = await _plain.request<dynamic>(
        req.path,
        data: req.data,
        queryParameters: req.queryParameters,
        options: Options(
          method: req.method,
          headers: headers,
          contentType: req.contentType,
          responseType: req.responseType,
          extra: {...req.extra, _retriedKey: true},
        ),
      );
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    } catch (_) {
      handler.next(original);
    }
  }
}
