part of 'safety_actions_bloc.dart';

sealed class SafetyActionsEvent {
  const SafetyActionsEvent();
}

class SafetyStepChosen extends SafetyActionsEvent {
  const SafetyStepChosen(this.step);
  final SafetyStep step;
}

class ReportReasonPicked extends SafetyActionsEvent {
  const ReportReasonPicked(this.reason);
  final ReportReason reason;
}

class ReportDetailsChanged extends SafetyActionsEvent {
  const ReportDetailsChanged(this.details);
  final String details;
}

class ReportAlsoBlockToggled extends SafetyActionsEvent {
  const ReportAlsoBlockToggled(this.value);
  final bool value;
}

class ReportSubmitted extends SafetyActionsEvent {
  const ReportSubmitted({
    required this.targetUserId,
    required this.context,
    this.contextId,
  });
  final String targetUserId;
  final ReportContext context;
  final String? contextId;
}

class BlockConfirmed extends SafetyActionsEvent {
  const BlockConfirmed(this.targetUserId);
  final String targetUserId;
}
