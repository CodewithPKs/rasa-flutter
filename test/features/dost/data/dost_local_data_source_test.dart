import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/services/pref_utils.dart';
import 'package:rasa/features/dost/data/datasources/dost_local_data_source.dart';
import 'package:rasa/features/dost/data/models/dost_models.dart';
import 'package:rasa/features/dost/domain/entities/dost_entities.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fake_secure_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final now = DateTime.utc(2026, 12, 3, 12);
  late FakeSecureStorage secure;
  late PrefUtils prefs;
  late DostLocalDataSourceImpl local;

  DostMessageModel turn(int i, {Duration age = Duration.zero}) =>
      DostMessageModel(
        DostMessage(
          role: i.isEven ? DostRole.user : DostRole.assistant,
          text: 'turn $i',
          at: now.subtract(age),
          sig: i.isEven ? null : 'sig$i',
        ),
      );

  List<dynamic> stored(String personaId) =>
      jsonDecode(secure.values['dost.chat.$personaId']!) as List<dynamic>;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = PrefUtils();
    await prefs.init();
    await prefs.clearAll();
    secure = FakeSecureStorage();
    local = DostLocalDataSourceImpl(
      secureStorage: secure,
      prefs: prefs,
      now: () => now,
    );
  });

  test('a chat is kept per persona as a JSON list of turns', () async {
    final reply = DostMessageModel(
      DostMessage(
        role: DostRole.assistant,
        text: 'Kya tum abhi safe ho?',
        at: now,
        sig: 'abc',
        crisis: true,
      ),
    );
    await local.saveChat('meera', [turn(0), reply]);

    expect(stored('meera'), [
      {'role': 'user', 'text': 'turn 0', 'at': '2026-12-03T12:00:00.000Z'},
      {
        'role': 'assistant',
        'text': 'Kya tum abhi safe ho?',
        'sig': 'abc',
        'at': '2026-12-03T12:00:00.000Z',
        'crisis': true,
      },
    ]);
    final back = await local.loadChat('meera');
    expect(back.map((m) => m.toEntity()), [
      turn(0).toEntity(),
      reply.toEntity(),
    ]);
    expect(await local.loadChat('kabir'), isEmpty);
  });

  test('only the last 300 turns are kept', () async {
    await local.saveChat('maa', [for (var i = 0; i < 350; i++) turn(i)]);

    final back = await local.loadChat('maa');
    expect(back, hasLength(DostLocalDataSourceImpl.maxMessages));
    expect(back.first.message.text, 'turn 50');
    expect(back.last.message.text, 'turn 349');
    expect(stored('maa'), hasLength(300));
  });

  test('turns older than 7 days are dropped and deleted on load', () async {
    await local.saveChat('aanya', [
      turn(0, age: const Duration(days: 8)),
      turn(1, age: const Duration(days: 7, minutes: 1)),
      turn(2, age: const Duration(days: 7)),
      turn(3, age: const Duration(days: 2)),
    ]);

    final back = await local.loadChat('aanya');
    expect(back.map((m) => m.message.text), ['turn 2', 'turn 3']);
    // Gone from the phone, not just hidden.
    expect(stored('aanya').map((j) => (j as Map)['text']), [
      'turn 2',
      'turn 3',
    ]);
  });

  test('a chat that has fully expired leaves nothing behind', () async {
    await local.saveChat('dost', [turn(0, age: const Duration(days: 9))]);

    expect(await local.loadChat('dost'), isEmpty);
    expect(secure.values.containsKey('dost.chat.dost'), isFalse);
  });

  test('a damaged chat reads as empty instead of failing', () async {
    secure.values['dost.chat.meera'] = '{not json';
    expect(await local.loadChat('meera'), isEmpty);
    secure.values['dost.chat.meera'] = '{"role":"user"}';
    expect(await local.loadChat('meera'), isEmpty);
  });

  test('clearing removes only that persona’s chat', () async {
    await local.saveChat('meera', [turn(0)]);
    await local.saveChat('kabir', [turn(0)]);

    await local.clearChat('meera');

    expect(secure.values.containsKey('dost.chat.meera'), isFalse);
    expect(await local.loadChat('kabir'), hasLength(1));
  });

  test(
    'signing out (clearAll) removes every chat and the consent flag',
    () async {
      await local.saveChat('meera', [turn(0)]);
      // A persona the server might add later is found through the index.
      await local.saveChat('newpersona', [turn(0)]);
      await local.giveConsent();

      await local.clearAll();

      expect(secure.values, isEmpty);
      expect(local.consent(), isFalse);
      expect(prefs.getString(key: DostLocalDataSourceImpl.chatIdsKey), isNull);
    },
  );

  test('consent is a flag in prefs under dost.consent.v1', () async {
    expect(local.consent(), isFalse);
    await local.giveConsent();
    expect(local.consent(), isTrue);
    expect(prefs.getBool(key: 'dost.consent.v1'), isTrue);
    expect(secure.values, isEmpty, reason: 'nothing else is stored');
  });
}
