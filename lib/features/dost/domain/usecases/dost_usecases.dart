import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/dost_entities.dart';
import '../repositories/dost_repository.dart';
import '../utils/dost_chat_rules.dart';

class GetDostStatus implements UseCase<DostStatus, NoParams> {
  const GetDostStatus(this._r);
  final DostRepository _r;
  @override
  Future<Either<Failure, DostStatus>> call(NoParams p) => _r.status();
}

class SendDostMessageParams {
  const SendDostMessageParams({
    required this.personaId,
    required this.history,
    required this.text,
  });
  final String personaId;

  /// The chat so far, without the new message.
  final List<DostMessage> history;
  final String text;
}

class SendDostMessage implements UseCase<DostReply, SendDostMessageParams> {
  const SendDostMessage(this._r);
  final DostRepository _r;
  @override
  Future<Either<Failure, DostReply>> call(SendDostMessageParams p) =>
      _r.send(p.personaId, p.history, p.text);
}

class ReportDostReplyParams {
  const ReportDostReplyParams({
    required this.personaId,
    required this.history,
    required this.index,
    this.reason,
  });
  final String personaId;
  final List<DostMessage> history;

  /// Where the reported reply is in [history].
  final int index;
  final String? reason;
}

/// Sends the reported reply with up to 5 turns before it, so the team sees
/// what it answered.
class ReportDostReply implements UseCase<Unit, ReportDostReplyParams> {
  const ReportDostReply(this._r);
  final DostRepository _r;
  @override
  Future<Either<Failure, Unit>> call(ReportDostReplyParams p) => _r.report(
    p.personaId,
    dostReportWindow(p.history, p.index),
    reason: p.reason,
  );
}

/// Which chat: the persona it is with.
class DostChatParams {
  const DostChatParams(this.personaId);
  final String personaId;
}

class LoadDostChat implements UseCase<List<DostMessage>, DostChatParams> {
  const LoadDostChat(this._r);
  final DostRepository _r;
  @override
  Future<Either<Failure, List<DostMessage>>> call(DostChatParams p) =>
      _r.loadChat(p.personaId);
}

class SaveDostChatParams {
  const SaveDostChatParams(this.personaId, this.messages);
  final String personaId;
  final List<DostMessage> messages;
}

class SaveDostChat implements UseCase<Unit, SaveDostChatParams> {
  const SaveDostChat(this._r);
  final DostRepository _r;
  @override
  Future<Either<Failure, Unit>> call(SaveDostChatParams p) =>
      _r.saveChat(p.personaId, p.messages);
}

class ClearDostChat implements UseCase<Unit, DostChatParams> {
  const ClearDostChat(this._r);
  final DostRepository _r;
  @override
  Future<Either<Failure, Unit>> call(DostChatParams p) =>
      _r.clearChat(p.personaId);
}

class GetDostConsent implements UseCase<bool, NoParams> {
  const GetDostConsent(this._r);
  final DostRepository _r;
  @override
  Future<Either<Failure, bool>> call(NoParams p) => _r.consent();
}

class SetDostConsent implements UseCase<Unit, NoParams> {
  const SetDostConsent(this._r);
  final DostRepository _r;
  @override
  Future<Either<Failure, Unit>> call(NoParams p) => _r.giveConsent();
}
