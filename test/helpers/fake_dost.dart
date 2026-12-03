import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/features/dost/domain/entities/dost_entities.dart';
import 'package:rasa/features/dost/domain/repositories/dost_repository.dart';

const kMeera = DostPersona(
  id: 'meera',
  name: 'Meera',
  vibe: 'didi vibe',
  greeting:
      'Hey, main Meera hoon 🌸 Jo bhi mann mein hai, aaram se bolo. '
      'Kaisa chal raha hai?',
);
const kKabir = DostPersona(
  id: 'kabir',
  name: 'Kabir',
  vibe: 'bhai vibe',
  greeting: 'Yo, Kabir here 🤙 Bol, aaj kya scene hai? Main sun raha hoon.',
);
const kMaa = DostPersona(
  id: 'maa',
  name: 'Maa',
  vibe: 'mummy vibe',
  greeting: 'Beta, khana khaya? 🙂 Batao, aaj din kaisa raha?',
);
const kAanya = DostPersona(
  id: 'aanya',
  name: 'Aanya',
  vibe: 'girlfriend vibe',
  greeting: 'Heyy 🌸 tumhara hi wait kar rahi thi! Batao, aaj din kaisa gaya?',
  romantic: true,
);
const kDostPersona = DostPersona(
  id: 'dost',
  name: 'Dost',
  vibe: 'neutral',
  greeting: 'Hi, main Dost hoon 🙂 Batao, aaj kya chal raha hai?',
);

/// The five personas in the server's order.
const kDostPersonas = [kMeera, kKabir, kMaa, kAanya, kDostPersona];

/// A two-bubble reply, as the server sends it.
const kDostReply = DostReply(
  reply: 'Aww, sun ke bura laga 🫶\n\nBatao, kya hua aaj?',
  bubbles: ['Aww, sun ke bura laga 🫶', 'Batao, kya hua aaj?'],
  sig: 'sig-1',
  safety: DostSafety(),
  limit: DostLimit(used: 1, max: 20),
);

/// A reply the server flagged as a crisis.
const kDostCrisisReply = DostReply(
  reply: 'Main yahin hoon.\nKya tum abhi safe ho?',
  bubbles: ['Main yahin hoon.', 'Kya tum abhi safe ho?'],
  sig: 'sig-crisis',
  safety: DostSafety(category: 'self_harm', crisis: true),
  limit: DostLimit(used: 2, max: 20),
);

/// One message sent through [FakeDostRepository.send].
typedef SentDostMessage = ({
  String personaId,
  List<DostMessage> history,
  String text,
});

/// One report sent through [FakeDostRepository.report].
typedef SentDostReport = ({
  String personaId,
  List<DostMessage> turns,
  String? reason,
});

/// In-memory [DostRepository]. Set the fields to steer a test.
class FakeDostRepository implements DostRepository {
  DostStatus statusAnswer = const DostStatus(
    enabled: true,
    personas: kDostPersonas,
    limit: DostLimit(used: 0, max: 20),
  );
  Failure? statusFailure;
  bool consented = false;

  /// What every send answers, unless [queued] has answers waiting.
  DostReply reply = kDostReply;
  Failure? sendFailure;

  /// Answers for the next sends, in order.
  final List<Either<Failure, DostReply>> queued = [];

  /// While set, a send waits for it before answering.
  Completer<void>? gate;

  Failure? reportFailure;

  /// The chats "on the phone", by persona.
  final Map<String, List<DostMessage>> chats = {};

  final List<SentDostMessage> sent = [];
  final List<SentDostReport> reports = [];
  final List<String> cleared = [];

  @override
  Future<Either<Failure, DostStatus>> status() async =>
      statusFailure != null ? Left(statusFailure!) : Right(statusAnswer);

  @override
  Future<Either<Failure, DostReply>> send(
    String personaId,
    List<DostMessage> history,
    String text,
  ) async {
    sent.add((personaId: personaId, history: history, text: text));
    if (gate != null) await gate!.future;
    if (queued.isNotEmpty) return queued.removeAt(0);
    if (sendFailure != null) return Left(sendFailure!);
    return Right(reply);
  }

  @override
  Future<Either<Failure, Unit>> report(
    String personaId,
    List<DostMessage> turns, {
    String? reason,
  }) async {
    reports.add((personaId: personaId, turns: turns, reason: reason));
    if (reportFailure != null) return Left(reportFailure!);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, List<DostMessage>>> loadChat(String personaId) async =>
      Right(chats[personaId] ?? const []);

  @override
  Future<Either<Failure, Unit>> saveChat(
    String personaId,
    List<DostMessage> messages,
  ) async {
    chats[personaId] = List.of(messages);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> clearChat(String personaId) async {
    chats.remove(personaId);
    cleared.add(personaId);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, bool>> consent() async => Right(consented);

  @override
  Future<Either<Failure, Unit>> giveConsent() async {
    consented = true;
    return const Right(unit);
  }
}

/// A saved turn, [minutesAgo] minutes old.
DostMessage dostTurn(
  DostRole role,
  String text, {
  int minutesAgo = 5,
  String? sig,
  bool crisis = false,
}) => DostMessage(
  role: role,
  text: text,
  at: DateTime.now().subtract(Duration(minutes: minutesAgo)),
  sig: sig ?? (role == DostRole.assistant ? 'sig-$text' : null),
  crisis: crisis,
);
