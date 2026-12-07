import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/features/dost/domain/entities/dost_entities.dart';
import 'package:rasa/features/dost/domain/failures/dost_failures.dart';
import 'package:rasa/features/dost/domain/usecases/dost_usecases.dart';
import 'package:rasa/features/dost/domain/utils/dost_chat_rules.dart';
import 'package:rasa/features/dost/presentation/chat/bloc/dost_chat_bloc.dart';

import '../../../helpers/fake_dost.dart';
import '../../../helpers/fake_safety.dart';

void main() {
  late FakeDostRepository repo;
  late FakeExternalActions actions;
  late List<Duration> pauses;

  DostChatBloc build() => DostChatBloc(
    loadChat: LoadDostChat(repo),
    saveChat: SaveDostChat(repo),
    clearChat: ClearDostChat(repo),
    sendMessage: SendDostMessage(repo),
    reportReply: ReportDostReply(repo),
    actions: actions,
    // No real waiting in unit tests; just record the pauses asked for.
    wait: (d) async => pauses.add(d),
  );

  Future<DostChatBloc> opened({
    DostPersona persona = kMeera,
    bool plus = false,
  }) async {
    final bloc = build()..add(DostChatOpened(persona, plus: plus));
    await bloc.stream.firstWhere((s) => s.status == DostChatStatus.ready);
    return bloc;
  }

  /// The state once the send under way is answered and fully shown (or
  /// refused). Listen before adding the event so no state is missed.
  Future<DostChatState> settled(DostChatBloc bloc) =>
      bloc.stream.skipWhile((s) => !s.sending).firstWhere((s) => !s.typing);

  /// Sends [text] and waits until the reply is fully shown or refused.
  Future<DostChatState> send(DostChatBloc bloc, String text) {
    final done = settled(bloc);
    bloc.add(DostMessageSent(text));
    return done;
  }

  setUp(() {
    repo = FakeDostRepository();
    actions = FakeExternalActions();
    pauses = [];
  });

  test('opening shows the chat saved on the phone', () async {
    repo.chats['meera'] = [
      dostTurn(DostRole.user, 'hi'),
      dostTurn(DostRole.assistant, 'Hello!'),
    ];
    final bloc = await opened();

    expect(bloc.state.messages.map((m) => m.text), ['hi', 'Hello!']);
    expect(bloc.state.canSend, isTrue);
    await bloc.close();
  });

  test('a reply is saved with its sig, then shown bubble by bubble', () async {
    repo.chats['meera'] = [dostTurn(DostRole.user, 'hi')];
    final bloc = await opened();
    final hidden = <int>[];
    final sub = bloc.stream.listen((s) => hidden.add(s.hiddenBubbles));

    final s = await send(bloc, '  aaj mood off hai  ');
    await sub.cancel();

    final sent = repo.sent.single;
    expect(sent.personaId, 'meera');
    expect(sent.text, 'aaj mood off hai');
    expect(sent.history.map((m) => m.text), ['hi'], reason: 'history only');

    expect(s.messages.map((m) => m.text), [
      'hi',
      'aaj mood off hai',
      kDostReply.reply,
    ]);
    final saved = repo.chats['meera']!;
    expect(saved.last.role, DostRole.assistant);
    expect(saved.last.text, kDostReply.reply, reason: 'exactly as received');
    expect(saved.last.sig, 'sig-1');
    expect(saved.last.crisis, isFalse);

    // Two bubbles: both hidden, then one, then none.
    expect(hidden.where((h) => h > 0).toList(), [2, 1]);
    expect(hidden.last, 0);
    expect(pauses.last, dostTypingPause('Batao, kya hua aaj?'));
    expect(
      pauses.first,
      lessThanOrEqualTo(dostTypingPause(kDostReply.bubbles.first)),
    );
    await bloc.close();
  });

  test('while Dost is typing, another send waits', () async {
    final bloc = await opened();
    final done = settled(bloc);
    bloc
      ..add(const DostMessageSent('one'))
      ..add(const DostMessageSent('two'));
    await done;

    expect(repo.sent.map((m) => m.text), ['one']);
    await bloc.close();
  });

  test('a crisis reply keeps its flag on the phone', () async {
    repo.reply = kDostCrisisReply;
    final bloc = await opened();

    final s = await send(bloc, 'sab khatam karna hai');

    expect(s.messages.last.crisis, isTrue);
    expect(repo.chats['meera']!.last.crisis, isTrue);
    await bloc.close();
  });

  test('the daily limit locks the chat and hands the text back', () async {
    repo.sendFailure = DostLimitFailure(
      message: 'Aaj ke 20 messages ho gaye — raat 12 baje reset honge 🌙',
    );
    final bloc = await opened();

    final s = await send(bloc, 'ek aur baat');

    expect(s.lock, DostChatLock.limit);
    expect(s.lockFailure, isA<DostLimitFailure>());
    expect(
      (s.lockFailure! as DostLimitFailure).serverMessage,
      'Aaj ke 20 messages ho gaye — raat 12 baje reset honge 🌙',
      reason: 'the server’s words, for the banner',
    );
    expect(s.canSend, isFalse);
    expect(s.messages, isEmpty, reason: 'the unsent turn is not kept');
    expect(s.returnedText, 'ek aur baat');
    expect(s.returnedTick, 1);
    expect(repo.chats['meera'], isNull, reason: 'nothing saved');
    await bloc.close();
  });

  test('switched off on the server: locked with its words', () async {
    final off = DostOffFailure(message: 'Dost abhi band hai');
    repo.sendFailure = off;
    final bloc = await opened();

    final s = await send(bloc, 'hello?');

    expect(s.lock, DostChatLock.off);
    expect(s.lockFailure, same(off));
    expect(off.serverMessage, 'Dost abhi band hai');
    await bloc.close();
  });

  test('an empty reply counts as busy, with no words of its own', () async {
    repo.reply = const DostReply(reply: '  ');
    final bloc = await opened();

    final s = await send(bloc, 'hello');

    expect(s.notice, DostChatNotice.failed);
    expect(s.noticeFailure, isA<DostBusyFailure>());
    expect((s.noticeFailure! as DostBusyFailure).serverMessage, isNull);
    expect(s.returnedText, 'hello');
    expect(s.locked, isFalse);
    await bloc.close();
  });

  test('resting or busy: say so, give the text back, allow a retry', () async {
    repo.chats['meera'] = [dostTurn(DostRole.user, 'hi')];
    repo.queued.add(
      Left(DostBusyFailure(message: 'Dost abhi thoda aaram kar raha hai')),
    );
    final bloc = await opened();

    final s = await send(bloc, 'suno na');

    expect(s.notice, DostChatNotice.failed);
    expect(s.noticeFailure, isA<DostBusyFailure>());
    expect(s.noticeFailure!.message, 'Dost abhi thoda aaram kar raha hai');
    expect(s.returnedText, 'suno na');
    expect(s.messages.map((m) => m.text), ['hi']);
    expect(s.locked, isFalse);
    expect(s.canSend, isTrue);

    final again = await send(bloc, 'suno na');
    expect(again.messages.map((m) => m.text), [
      'hi',
      'suno na',
      kDostReply.reply,
    ]);
    expect(repo.sent.last.history.map((m) => m.text), ['hi']);
    await bloc.close();
  });

  test('offline: the generic failure goes to the notice', () async {
    repo.sendFailure = NetworkFailure();
    final bloc = await opened();

    final s = await send(bloc, 'hello');

    expect(s.noticeFailure, isA<NetworkFailure>());
    expect(s.noticeTick, 1);
    await bloc.close();
  });

  test('a report sends the reply and up to 5 turns before it', () async {
    repo.chats['kabir'] = [
      for (var i = 0; i < 8; i++)
        dostTurn(i.isEven ? DostRole.user : DostRole.assistant, 'turn $i'),
    ];
    final bloc = await opened(persona: kKabir);

    bloc.add(const DostReplyReported(7));
    final s = await bloc.stream.firstWhere((s) => s.noticeTick == 1);

    expect(s.notice, DostChatNotice.reported);
    final report = repo.reports.single;
    expect(report.personaId, 'kabir');
    expect(report.turns.map((m) => m.text), [
      'turn 2',
      'turn 3',
      'turn 4',
      'turn 5',
      'turn 6',
      'turn 7',
    ]);
    await bloc.close();
  });

  test('the person’s own message can’t be reported', () async {
    repo.chats['kabir'] = [dostTurn(DostRole.user, 'hi')];
    final bloc = await opened(persona: kKabir);

    bloc.add(const DostReplyReported(0));
    await Future<void>.delayed(Duration.zero);

    expect(repo.reports, isEmpty);
    await bloc.close();
  });

  test('a failed report says so', () async {
    repo.chats['kabir'] = [dostTurn(DostRole.assistant, 'hmm')];
    repo.reportFailure = NetworkFailure();
    final bloc = await opened(persona: kKabir);

    bloc.add(const DostReplyReported(0));
    final s = await bloc.stream.firstWhere((s) => s.noticeTick == 1);

    expect(s.notice, DostChatNotice.reportFailed);
    await bloc.close();
  });

  test('clearing empties the chat and the phone', () async {
    repo.chats['maa'] = [dostTurn(DostRole.user, 'hi')];
    final bloc = await opened(persona: kMaa);

    bloc.add(const DostChatCleared());
    final s = await bloc.stream.firstWhere((s) => s.messages.isEmpty);
    await Future<void>.delayed(Duration.zero);

    expect(s.messages, isEmpty);
    expect(repo.cleared, ['maa']);
    expect(repo.chats['maa'], isNull);
    await bloc.close();
  });

  test('helpline buttons open the dialer; a failure is reported', () async {
    final bloc = await opened();

    bloc.add(const DostHelplineCalled('14416'));
    await Future<void>.delayed(Duration.zero);
    expect(actions.calls, ['14416']);

    actions.ok = false;
    bloc.add(const DostHelplineCalled('112'));
    final s = await bloc.stream.firstWhere((s) => s.noticeTick == 1);
    expect(s.notice, DostChatNotice.callFailed);
    expect(s.calledNumber, '112');
    await bloc.close();
  });
}
