import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/dost_entities.dart';

/// Rasa Dost, the private AI companion. Chats live only on this phone; the
/// server sees the recent turns of one chat while it writes a reply.
abstract interface class DostRepository {
  /// Whether Dost is on, the personas, today's count and Plus.
  Future<Either<Failure, DostStatus>> status();

  /// Sends [text] to [personaId] with the recent [history] of that chat.
  Future<Either<Failure, DostReply>> send(
    String personaId,
    List<DostMessage> history,
    String text,
  );

  /// Reports a reply: [turns] ends with it, with a few turns before it.
  Future<Either<Failure, Unit>> report(
    String personaId,
    List<DostMessage> turns, {
    String? reason,
  });

  /// The chat with [personaId] kept on this phone (the last 7 days).
  Future<Either<Failure, List<DostMessage>>> loadChat(String personaId);

  /// Keeps [messages] on this phone (the last 300).
  Future<Either<Failure, Unit>> saveChat(
    String personaId,
    List<DostMessage> messages,
  );

  /// Deletes the chat with [personaId] from this phone.
  Future<Either<Failure, Unit>> clearChat(String personaId);

  /// Whether the person has read and accepted what Dost is.
  Future<Either<Failure, bool>> consent();

  /// Records that the person accepted.
  Future<Either<Failure, Unit>> giveConsent();
}
