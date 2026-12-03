import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/features/dost/data/models/dost_models.dart';
import 'package:rasa/features/dost/domain/entities/dost_entities.dart';

void main() {
  group('round-trips: fromJson → entity → fromEntity → toJson', () {
    test('GET /dost with the personas in order', () {
      const json = {
        'enabled': true,
        'personas': [
          {
            'id': 'meera',
            'name': 'Meera',
            'vibe': 'didi vibe',
            'greeting': 'Hey, main Meera hoon 🌸',
            'romantic': false,
          },
          {
            'id': 'aanya',
            'name': 'Aanya',
            'vibe': 'girlfriend vibe',
            'greeting': 'Heyy 🌸',
            'romantic': true,
          },
        ],
        'limit': {'used': 3, 'max': 20},
        'plus': false,
      };
      final e = DostStatusModel.fromJson(json).toEntity();
      expect(e.personas.map((p) => p.id), ['meera', 'aanya']);
      expect(e.personas.last.romantic, isTrue);
      expect(e.limit, const DostLimit(used: 3, max: 20));
      expect(DostStatusModel.fromEntity(e).toJson(), json);
    });

    test('a persona', () {
      const json = {
        'id': 'kabir',
        'name': 'Kabir',
        'vibe': 'bhai vibe',
        'greeting': 'Yo, Kabir here 🤙',
        'romantic': false,
      };
      final e = DostPersonaModel.fromJson(json).toEntity();
      expect(DostPersonaModel.fromEntity(e).toJson(), json);
    });

    test('a limit', () {
      const json = {'used': 20, 'max': 20};
      final e = DostLimitModel.fromJson(json).toEntity();
      expect(DostLimitModel.fromEntity(e).toJson(), json);
    });

    test('a reply with a crisis label', () {
      const json = {
        'reply': 'Main yahin hoon.\nKya tum abhi safe ho?',
        'bubbles': ['Main yahin hoon.', 'Kya tum abhi safe ho?'],
        'sig': 'abc_DEF-123',
        'safety': {'category': 'self_harm', 'crisis': true},
        'limit': {'used': 4, 'max': 20},
      };
      final e = DostReplyModel.fromJson(json).toEntity();
      expect(e.crisis, isTrue);
      expect(DostReplyModel.fromEntity(e).toJson(), json);
    });

    test('a reply without a safety label', () {
      const json = {
        'reply': 'Haha same 😂',
        'bubbles': ['Haha same 😂'],
        'sig': 's',
        'safety': null,
        'limit': {'used': 1, 'max': 100},
      };
      final e = DostReplyModel.fromJson(json).toEntity();
      expect(e.crisis, isFalse);
      expect(DostReplyModel.fromEntity(e).toJson(), json);
    });

    test('a saved reply keeps its signature and crisis flag', () {
      const json = {
        'role': 'assistant',
        'text': 'Main yahin hoon.\nKya tum abhi safe ho?',
        'sig': 'abc_DEF-123',
        'at': '2026-12-03T10:15:00.000Z',
        'crisis': true,
      };
      final e = DostMessageModel.fromJson(json).toEntity();
      expect(e.role, DostRole.assistant);
      expect(e.crisis, isTrue);
      expect(DostMessageModel.fromEntity(e).toJson(), json);
    });

    test('a saved message of the person has no sig or crisis keys', () {
      const json = {
        'role': 'user',
        'text': 'aaj mood off hai',
        'at': '2026-12-03T10:14:00.000Z',
      };
      final e = DostMessageModel.fromJson(json).toEntity();
      expect(e.fromUser, isTrue);
      expect(e.sig, isNull);
      expect(DostMessageModel.fromEntity(e).toJson(), json);
    });
  });

  test('the reply text is kept exactly, spaces and all (it is signed)', () {
    final e = DostReplyModel.fromJson(const {
      'reply': '  Hi \n\n there ',
      'sig': 's',
    }).toEntity();
    expect(e.reply, '  Hi \n\n there ');
  });

  test('missing fields read as safe defaults', () {
    final s = DostStatusModel.fromJson(const {}).toEntity();
    expect(s.enabled, isFalse);
    expect(s.personas, isEmpty);
    expect(s.plus, isFalse);
    final m = DostMessageModel.fromJson(const {'text': 'hi'}).toEntity();
    expect(m.role, DostRole.user);
    // An unreadable time counts as long ago, so the chat expires it.
    expect(m.at.year, 1970);
  });

  group('dostChatBody', () {
    DostMessage turn(int i) => DostMessage(
      role: i.isEven ? DostRole.user : DostRole.assistant,
      text: 'turn $i',
      at: DateTime(2026, 12, 3, 10, i),
      sig: i.isEven ? null : 'sig$i',
    );

    test('sends the last 24 turns, ending with the new message', () {
      final history = [for (var i = 0; i < 30; i++) turn(i)];
      final body = dostChatBody('meera', history, 'naya message');
      final messages = body['messages'] as List;
      expect(body['persona'], 'meera');
      expect(messages, hasLength(24));
      expect(messages.last, {'role': 'user', 'text': 'naya message'});
      // turns 7..29, then the new one
      expect(messages.first, {
        'role': 'assistant',
        'text': 'turn 7',
        'sig': 'sig7',
      });
    });

    test(
      'replies go back with their sig; the person’s turns never have one',
      () {
        final body = dostChatBody('kabir', [turn(0), turn(1)], 'aur?');
        expect(body['messages'], [
          {'role': 'user', 'text': 'turn 0'},
          {'role': 'assistant', 'text': 'turn 1', 'sig': 'sig1'},
          {'role': 'user', 'text': 'aur?'},
        ]);
      },
    );

    test('a turn longer than the server takes is left out', () {
      final long = DostMessage(
        role: DostRole.assistant,
        text: 'x' * 2001,
        at: DateTime(2026, 12, 3),
        sig: 's',
      );
      final body = dostChatBody('maa', [long], 'hi');
      expect(body['messages'], [
        {'role': 'user', 'text': 'hi'},
      ]);
    });
  });

  group('dostReportBody', () {
    final turns = [
      DostMessage(role: DostRole.user, text: 'hi', at: DateTime(2026)),
      DostMessage(
        role: DostRole.assistant,
        text: 'weird reply',
        at: DateTime(2026),
        sig: 'secret',
      ),
    ];

    test('turns go without signatures, and no reason when none is given', () {
      expect(dostReportBody('dost', turns), {
        'persona': 'dost',
        'messages': [
          {'role': 'user', 'text': 'hi'},
          {'role': 'assistant', 'text': 'weird reply'},
        ],
      });
    });

    test('a reason is trimmed and sent', () {
      final body = dostReportBody('dost', turns, reason: '  rude  ');
      expect(body['reason'], 'rude');
      expect(
        dostReportBody('dost', turns, reason: '  ').containsKey('reason'),
        isFalse,
      );
    });
  });
}
