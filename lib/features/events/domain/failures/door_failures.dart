import 'package:rasa/core/app/failure.dart';

enum TicketProblem {
  notATicket('NOT_A_TICKET'),
  otherEvent('OTHER_EVENT'),
  alreadyIn('ALREADY_IN'),
  notValid('NOT_VALID');

  const TicketProblem(this.code);

  /// The API's word for it.
  final String code;
}

/// The ticket must not be let in.
class TicketRefusedFailure extends Failure {
  TicketRefusedFailure(
    this.problem, {
    super.message = 'This ticket can’t come in.',
    super.code = 400,
  });

  final TicketProblem problem;
}
