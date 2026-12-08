import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/features/dating/domain/entities/dating_entities.dart';
import 'package:rasa/features/dating/domain/repositories/dating_repository.dart';
import 'package:rasa/features/dating/domain/usecases/dating_usecases.dart';
import 'package:rasa/features/dating/presentation/bloc/chat_bloc.dart';

typedef _Messages = Either<Failure, List<DatingMessage>>;
typedef _Sent = Either<Failure, DatingMessage>;

/// Every load and every send waits for the test to answer it.
class _Chat implements DatingRepository {
  final loads = <Completer<_Messages>>[];
  final sends = <Completer<_Sent>>[];
  final read = <String>[];

  @override
  Future<_Messages> messages(String conversationId, String myUserId) {
    loads.add(Completer());
    return loads.last.future;
  }

  @override
  Future<_Sent> sendMessage(String conversationId, String text) {
    sends.add(Completer());
    return sends.last.future;
  }

  @override
  Future<Either<Failure, Unit>> markRead(String conversationId) async {
    read.add(conversationId);
    return const Right(unit);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

DatingMessage _mine(String id, [String? text]) =>
    DatingMessage(id: id, fromMe: true, text: text ?? id);
DatingMessage _theirs(String id) =>
    DatingMessage(id: id, fromMe: false, text: id);

void main() {
  late _Chat repo;
  late ChatBloc bloc;
  late List<ChatState> seen;

  Future<void> settle() => Future<void>.delayed(Duration.zero);
  List<String> texts() => [for (final m in bloc.state.messages) m.text];

  Future<void> answer(List<DatingMessage> messages) async {
    repo.loads.last.complete(Right(messages));
    await settle();
  }

  Future<void> refresh() async {
    bloc.add(const ChatRefreshed());
    await settle();
  }

  Future<void> send(String text) async {
    bloc.add(ChatMessageSent(text));
    await settle();
  }

  Future<void> open(List<DatingMessage> messages) async {
    bloc.add(const ChatOpened(conversationId: 'c1', myUserId: 'me'));
    await settle();
    await answer(messages);
    seen.clear();
    repo.read.clear();
  }

  setUp(() {
    repo = _Chat();
    bloc = ChatBloc(
      getMessages: GetDatingMessages(repo),
      sendMessage: SendDatingMessage(repo),
      markRead: MarkConversationRead(repo),
    );
    seen = [];
    bloc.stream.listen(seen.add);
  });
  tearDown(() => bloc.close());

  test('a new message from them shows and is marked read', () async {
    await open([_theirs('a')]);

    await refresh();
    await answer([_theirs('a'), _theirs('b')]);

    expect(texts(), ['a', 'b']);
    expect(seen, hasLength(1));
    expect(repo.read, ['c1']);
  });

  test('nothing new: nothing is emitted and nothing marked read', () async {
    await open([_theirs('a'), _mine('b')]);

    await refresh();
    await answer([_theirs('a'), _mine('b')]);

    expect(seen, isEmpty);
    expect(repo.read, isEmpty);
  });

  test('only my own message is new (another phone): not marked read', () async {
    await open([_theirs('a')]);

    await refresh();
    await answer([_theirs('a'), _mine('b')]);

    expect(texts(), ['a', 'b']);
    expect(repo.read, isEmpty);
  });

  test('a failed refresh is silent, and the next one works', () async {
    await open([_theirs('a')]);

    await refresh();
    repo.loads.last.complete(Left(NetworkFailure()));
    await settle();
    expect(seen, isEmpty);
    expect(bloc.state.status, ChatStatus.ready);

    await refresh();
    await answer([_theirs('a'), _theirs('b')]);
    expect(texts(), ['a', 'b']);
  });

  test('refreshes never overlap, nor run over the first load', () async {
    await refresh();
    expect(repo.loads, isEmpty, reason: 'no chat is open yet');

    bloc.add(const ChatOpened(conversationId: 'c1', myUserId: 'me'));
    await settle();
    await refresh();
    expect(repo.loads, hasLength(1));
    await answer([]);

    await refresh();
    await refresh();
    await refresh();
    expect(repo.loads, hasLength(2));
    await answer([]);
    await refresh();
    expect(repo.loads, hasLength(3));
  });

  test('a refresh brings back a chat whose first load failed', () async {
    bloc.add(const ChatOpened(conversationId: 'c1', myUserId: 'me'));
    await settle();
    repo.loads.last.complete(Left(NetworkFailure()));
    await settle();
    expect(bloc.state.status, ChatStatus.failure);

    await refresh();
    await answer([_theirs('a')]);
    expect(bloc.state.status, ChatStatus.ready);
    expect(texts(), ['a']);
  });

  group('a message still being sent', () {
    test('stays, last, while the list does not have it', () async {
      await open([_theirs('a')]);
      await send('hi');

      await refresh();
      await answer([_theirs('a'), _theirs('b')]);

      expect(texts(), ['a', 'b', 'hi']);
      expect(bloc.state.messages.last.isLocal, isTrue);
      expect(bloc.state.sending, isTrue);
    });

    test('is not doubled when the list has it before the send ends', () async {
      await open([_mine('old', 'hi')]);
      await send('hi');

      await refresh();
      await answer([_mine('old', 'hi'), _mine('s1', 'hi')]);
      expect(texts(), ['hi', 'hi']);
      expect(bloc.state.messages.last.id, 's1');

      repo.sends.single.complete(Right(_mine('s1', 'hi')));
      await settle();
      expect([for (final m in bloc.state.messages) m.id], ['old', 's1']);
      expect(bloc.state.sending, isFalse);
    });

    test(
      'an older message with the same text is not mistaken for it',
      () async {
        await open([_mine('old', 'hi')]);
        await send('hi');

        await refresh();
        await answer([_mine('old', 'hi')]);

        expect(texts(), ['hi', 'hi']);
      },
    );

    test('once sent, a list asked for earlier does not drop it', () async {
      await open([_theirs('a')]);
      await refresh();
      await send('hi');
      repo.sends.single.complete(Right(_mine('s1', 'hi')));
      await settle();
      expect(bloc.state.messages.last.id, 's1');

      await answer([_theirs('a'), _theirs('b')]);
      expect(texts(), ['a', 'b', 'hi']);

      await refresh();
      await answer([_theirs('a'), _theirs('b'), _mine('s1', 'hi')]);
      expect(texts(), ['a', 'b', 'hi']);
    });

    test('two of the same are both kept, once each', () async {
      await open([]);
      await send('hi');
      await send('hi');

      await refresh();
      await answer([_mine('s2', 'hi')]);
      expect(texts(), ['hi', 'hi']);

      repo.sends[0].complete(Right(_mine('s1', 'hi')));
      await settle();
      repo.sends[1].complete(Right(_mine('s2', 'hi')));
      await settle();
      expect({for (final m in bloc.state.messages) m.id}, {'s1', 's2'});
      expect(bloc.state.messages, hasLength(2));
      expect(bloc.state.sending, isFalse);
    });

    test('sent during the first load: it is there after it', () async {
      bloc.add(const ChatOpened(conversationId: 'c1', myUserId: 'me'));
      await settle();
      await send('hi');
      await answer([_mine('old', 'hi'), _theirs('a')]);

      expect(texts(), ['hi', 'a', 'hi']);
    });

    test('that fails comes off and says why, after a refresh too', () async {
      await open([_theirs('a')]);
      await send('hi');
      await refresh();
      await answer([_theirs('a')]);

      repo.sends.single.complete(Left(NetworkFailure()));
      await settle();

      expect(texts(), ['a']);
      expect(bloc.state.failTick, 1);
      expect(bloc.state.failure, isA<NetworkFailure>());
      expect(bloc.state.sending, isFalse);
    });

    test('a lost answer is no failure when the list already has it', () async {
      await open([]);
      await send('hi');
      await refresh();
      await answer([_mine('s1', 'hi')]);

      repo.sends.single.complete(Left(NetworkFailure()));
      await settle();

      expect(texts(), ['hi']);
      expect(bloc.state.failTick, 0);
    });
  });

  test('older messages stay when the page of 50 moves on', () async {
    final page = [for (var i = 0; i < 50; i++) _theirs('m$i')];
    await open(page);

    await refresh();
    await answer([...page.skip(1), _theirs('m50')]);

    expect(texts(), [for (var i = 0; i <= 50; i++) 'm$i']);
  });

  test('closed during a refresh: nothing happens, nothing is read', () async {
    await open([]);
    await refresh();
    await bloc.close();
    await answer([_theirs('a')]);

    expect(seen, isEmpty);
    expect(repo.read, isEmpty);
  });
}
