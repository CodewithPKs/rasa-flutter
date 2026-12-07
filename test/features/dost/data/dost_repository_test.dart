import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/services/networking/endpoints.dart';
import 'package:rasa/core/services/pref_utils.dart';
import 'package:rasa/features/dost/data/datasources/dost_local_data_source.dart';
import 'package:rasa/features/dost/data/datasources/dost_remote_data_source.dart';
import 'package:rasa/features/dost/data/repositories/dost_repository_impl.dart';
import 'package:rasa/features/dost/domain/entities/dost_entities.dart';
import 'package:rasa/features/dost/domain/failures/dost_failures.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fake_networking.dart';
import '../../../helpers/fake_secure_storage.dart';

SuccessResponse _ok(Object data, {String status = '200'}) => SuccessResponse(
  successMessage: '',
  statusCode: status,
  rawData: {'success': true, 'data': data},
  data: data,
);

ErrorResponse _error(String status, String code, String message) =>
    ErrorResponse(
      errorMessage: 'Something went wrong!',
      errorCode: status,
      data: null,
      rawData: {
        'success': false,
        'error': {'code': code, 'message': message},
      },
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeNetworking net;
  late FakeSecureStorage secure;
  late DostRepositoryImpl repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = PrefUtils();
    await prefs.init();
    await prefs.clearAll();
    net = FakeNetworking();
    secure = FakeSecureStorage();
    repo = DostRepositoryImpl(
      remote: DostRemoteDataSourceImpl(networking: net),
      local: DostLocalDataSourceImpl(secureStorage: secure, prefs: prefs),
    );
  });

  test('status: GET /dost, personas in the server’s order', () async {
    net.response = _ok({
      'enabled': true,
      'personas': [
        for (final id in ['meera', 'kabir', 'maa', 'aanya', 'dost'])
          {
            'id': id,
            'name': id,
            'vibe': '',
            'greeting': 'hi',
            'romantic': false,
          },
      ],
      'limit': {'used': 2, 'max': 20},
      'plus': true,
    });

    final s = (await repo.status()).getOrElse((_) => throw 'failed');

    expect(net.lastCall.method, 'GET');
    expect(net.lastCall.endpoint, Endpoints.dost);
    expect(s.enabled, isTrue);
    expect(s.plus, isTrue);
    expect(s.personas.map((p) => p.id), [
      'meera',
      'kabir',
      'maa',
      'aanya',
      'dost',
    ]);
  });

  test('send: POST /dost/chat with the turns; the reply comes back', () async {
    net.response = _ok({
      'reply': 'Aww\nBatao',
      'bubbles': ['Aww', 'Batao'],
      'sig': 'sig-new',
      'safety': {'category': 'none', 'crisis': false},
      'limit': {'used': 3, 'max': 20},
    }, status: '201');
    final history = [
      DostMessage(role: DostRole.user, text: 'hi', at: DateTime(2026, 12, 3)),
      DostMessage(
        role: DostRole.assistant,
        text: 'Hello!',
        at: DateTime(2026, 12, 3),
        sig: 'sig-old',
      ),
    ];

    final reply = (await repo.send(
      'meera',
      history,
      'mood off hai',
    )).getOrElse((_) => throw 'failed');

    expect(net.lastCall.method, 'POST');
    expect(net.lastCall.endpoint, Endpoints.dostChat);
    expect(net.lastCall.data, {
      'persona': 'meera',
      'messages': [
        {'role': 'user', 'text': 'hi'},
        {'role': 'assistant', 'text': 'Hello!', 'sig': 'sig-old'},
        {'role': 'user', 'text': 'mood off hai'},
      ],
    });
    expect(reply.reply, 'Aww\nBatao');
    expect(reply.sig, 'sig-new');
    expect(reply.limit, const DostLimit(used: 3, max: 20));
  });

  group('refusals carry the server’s words', () {
    Future<Failure> failureFor(ErrorResponse response) async {
      net.response = response;
      return (await repo.send('kabir', const [], 'hi')).getLeft().toNullable()!;
    }

    test('DOST_LIMIT (429) is the daily limit', () async {
      final f = await failureFor(
        _error(
          '429',
          'DOST_LIMIT',
          'Aaj ke 20 messages ho gaye — raat 12 baje reset honge 🌙',
        ),
      );
      expect(f, isA<DostLimitFailure>());
      expect(
        f.message,
        'Aaj ke 20 messages ho gaye — raat 12 baje reset honge 🌙',
      );
      expect(
        (f as DostLimitFailure).serverMessage,
        'Aaj ke 20 messages ho gaye — raat 12 baje reset honge 🌙',
        reason: 'shown as it is',
      );
      expect(f.code, 429);
    });

    test('DOST_RESTING, AI_BUSY and AI_ERROR can be tried again', () async {
      for (final code in ['DOST_RESTING', 'AI_BUSY', 'AI_ERROR']) {
        final f = await failureFor(
          _error('503', code, 'Thodi der baad try karo'),
        );
        expect(f, isA<DostBusyFailure>(), reason: code);
        expect(f.message, 'Thodi der baad try karo');
        expect((f as DostBusyFailure).serverMessage, 'Thodi der baad try karo');
      }
    });

    test('DOST_OFF (403) means switched off', () async {
      final f = await failureFor(
        _error('403', 'DOST_OFF', 'Dost abhi band hai'),
      );
      expect(f, isA<DostOffFailure>());
      expect(f.message, 'Dost abhi band hai');
      expect((f as DostOffFailure).serverMessage, 'Dost abhi band hai');
    });

    test('a 429 from the rate limiter is not the daily limit', () async {
      final f = await failureFor(
        _error(
          '429',
          'ThrottlerException',
          'ThrottlerException: Too Many Requests',
        ),
      );
      expect(f, isA<ServerFailure>());
      expect((f as ServerFailure).errorCode, 'ThrottlerException');
    });

    test('no response at all is a network failure', () async {
      net.error = InternetException();
      final f = (await repo.send(
        'kabir',
        const [],
        'hi',
      )).getLeft().toNullable();
      expect(f, isA<NetworkFailure>());
    });
  });

  test('report: POST /dost/report with the turns, no signatures', () async {
    net.response = _ok({'ok': true}, status: '201');
    final turns = [
      DostMessage(role: DostRole.user, text: 'hi', at: DateTime(2026, 12, 3)),
      DostMessage(
        role: DostRole.assistant,
        text: 'weird',
        at: DateTime(2026, 12, 3),
        sig: 'secret',
      ),
    ];

    final res = await repo.report('aanya', turns);

    expect(res.isRight(), isTrue);
    expect(net.lastCall.endpoint, Endpoints.dostReport);
    expect(net.lastCall.data, {
      'persona': 'aanya',
      'messages': [
        {'role': 'user', 'text': 'hi'},
        {'role': 'assistant', 'text': 'weird'},
      ],
    });
  });

  test('a failed report says so', () async {
    net.response = _error(
      '400',
      'Bad Request',
      'messages must contain at least 1 elements',
    );
    final res = await repo.report('aanya', const []);
    expect(res.getLeft().toNullable(), isA<ServerFailure>());
  });

  test('chats and consent stay on the phone, never on the network', () async {
    final m = DostMessage(
      role: DostRole.user,
      text: 'secret',
      at: DateTime.now(),
    );

    await repo.saveChat('maa', [m]);
    final back = (await repo.loadChat('maa')).getOrElse((_) => const []);
    expect(back.single.text, 'secret');
    expect(secure.values.keys, ['dost.chat.maa']);

    expect((await repo.consent()).getOrElse((_) => true), isFalse);
    await repo.giveConsent();
    expect((await repo.consent()).getOrElse((_) => false), isTrue);

    await repo.clearChat('maa');
    expect((await repo.loadChat('maa')).getOrElse((_) => [m]), isEmpty);
    expect(net.calls, isEmpty);
  });
}
