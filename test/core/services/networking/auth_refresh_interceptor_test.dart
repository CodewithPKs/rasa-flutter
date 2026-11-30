import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/services/networking/auth_refresh_interceptor.dart';
import 'package:rasa/core/services/session_events.dart';
import 'package:rasa/core/utils/string_constants.dart';

import '../../../helpers/fake_secure_storage.dart';

/// A tiny backend: `/auth/refresh` swaps refresh tokens for a fresh access
/// token; every other path answers 200 only with the currently valid token.
class _Server implements HttpClientAdapter {
  _Server({this.refreshWorks = true, this.refreshFailStatus = 401});

  bool refreshWorks;

  /// What `/auth/refresh` answers when it doesn't work: 401 = session dead,
  /// 5xx = the server is down or restarting.
  int refreshFailStatus;
  String validAccess = 'fresh-access';
  int refreshCalls = 0;
  final List<String> seen = [];

  ResponseBody _json(Object body, int status) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    seen.add(
      '${options.path} ${options.headers['Authorization'] ?? ''}'.trim(),
    );
    if (options.path == '/auth/refresh') {
      refreshCalls++;
      if (!refreshWorks) return _json({'success': false}, refreshFailStatus);
      return _json({
        'success': true,
        'data': {'accessToken': validAccess, 'refreshToken': 'rotated-refresh'},
      }, 200);
    }
    if (options.headers['Authorization'] == 'Bearer $validAccess') {
      return _json({'success': true, 'data': 'ok:${options.path}'}, 200);
    }
    return _json({
      'success': false,
      'error': {'code': 'UnauthorizedException', 'message': 'Unauthorized'},
    }, 401);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Server server;
  late FakeSecureStorage storage;
  late SessionEvents events;
  late Dio api;

  void setUpWith({bool refreshWorks = true, int refreshFailStatus = 401}) {
    server = _Server(
      refreshWorks: refreshWorks,
      refreshFailStatus: refreshFailStatus,
    );
    storage = FakeSecureStorage({
      StringConstants.appAuthToken: 'expired-access',
      StringConstants.appRefreshToken: 'old-refresh',
    });
    events = SessionEvents();
    final options = BaseOptions(baseUrl: 'https://api.test');
    final plain = Dio(options)..httpClientAdapter = server;
    api = Dio(options)..httpClientAdapter = server;
    api.interceptors.addAll([
      // Stands in for NetworkingService reading the token at request time.
      InterceptorsWrapper(
        onRequest: (o, h) async {
          final t = await storage.read(StringConstants.appAuthToken);
          if (t != null) o.headers['Authorization'] = 'Bearer $t';
          h.next(o);
        },
      ),
      AuthRefreshInterceptor(
        storage: storage,
        baseOptions: options,
        sessionEvents: events,
        plainDio: plain,
      ),
    ]);
  }

  test(
    'an expired access token is refreshed once and the call succeeds',
    () async {
      setUpWith();
      final res = await api.get<dynamic>('/dating/feed');
      expect((res.data as Map)['data'], 'ok:/dating/feed');
      expect(server.refreshCalls, 1);
      expect(storage.values[StringConstants.appAuthToken], 'fresh-access');
      expect(
        storage.values[StringConstants.appRefreshToken],
        'rotated-refresh',
      );
    },
  );

  test(
    'parallel 401s at launch share ONE refresh (no rotation race)',
    () async {
      setUpWith();
      final results = await Future.wait([
        api.get<dynamic>('/dating/feed'),
        api.get<dynamic>('/profiles/me'),
        api.get<dynamic>('/spas'),
      ]);
      expect(results.map((r) => (r.data as Map)['data']), [
        'ok:/dating/feed',
        'ok:/profiles/me',
        'ok:/spas',
      ]);
      expect(server.refreshCalls, 1);
    },
  );

  test('a dead refresh token signals sign-out and the 401 surfaces', () async {
    setUpWith(refreshWorks: false);
    var expired = 0;
    events.expired.listen((_) => expired++);
    await expectLater(
      api.get<dynamic>('/dating/feed'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          401,
        ),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(expired, 1);
  });

  test('a server outage during refresh keeps the user signed in', () async {
    setUpWith(refreshWorks: false, refreshFailStatus: 502);
    var expired = 0;
    events.expired.listen((_) => expired++);
    await expectLater(
      api.get<dynamic>('/dating/feed'),
      throwsA(isA<DioException>()),
    );
    await Future<void>.delayed(Duration.zero);
    expect(expired, 0);
    expect(storage.values[StringConstants.appRefreshToken], 'old-refresh');

    // Once the server is back, the next call refreshes and works.
    server.refreshWorks = true;
    final res = await api.get<dynamic>('/dating/feed');
    expect((res.data as Map)['data'], 'ok:/dating/feed');
  });

  test('auth endpoints are never refreshed or retried', () async {
    setUpWith();
    await expectLater(
      api.post<dynamic>('/auth/verify-otp'),
      throwsA(isA<DioException>()),
    );
    expect(server.refreshCalls, 0);
  });
}
