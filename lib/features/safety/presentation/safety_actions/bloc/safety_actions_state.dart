part of 'safety_actions_bloc.dart';

/// menu → report (pick a reason) or block (confirm).
enum SafetyStep { menu, report, block }

/// What happened, for the screen that opened the sheet: a blocked person
/// should disappear from it (the deck moves on, the chat closes).
class SafetyOutcome extends Equatable {
  const SafetyOutcome({required this.reported, required this.blocked});
  final bool reported;
  final bool blocked;
  @override
  List<Object?> get props => [reported, blocked];
}

class SafetyActionsState extends Equatable {
  const SafetyActionsState({
    this.step = SafetyStep.menu,
    this.reason,
    this.details = '',
    this.alsoBlock = true,
    this.busy = false,
    this.failure,
    this.outcome,
  });

  final SafetyStep step;
  final ReportReason? reason;
  final String details;
  final bool alsoBlock;
  final bool busy;
  final Failure? failure;

  /// Set once the report or block went through; the sheet closes with it.
  final SafetyOutcome? outcome;

  bool get canReport => reason != null && !busy;

  SafetyActionsState copyWith({
    SafetyStep? step,
    ReportReason? Function()? reason,
    String? details,
    bool? alsoBlock,
    bool? busy,
    Failure? Function()? failure,
    SafetyOutcome? Function()? outcome,
  }) {
    return SafetyActionsState(
      step: step ?? this.step,
      reason: reason != null ? reason() : this.reason,
      details: details ?? this.details,
      alsoBlock: alsoBlock ?? this.alsoBlock,
      busy: busy ?? this.busy,
      failure: failure != null ? failure() : this.failure,
      outcome: outcome != null ? outcome() : this.outcome,
    );
  }

  @override
  List<Object?> get props => [
    step,
    reason,
    details,
    alsoBlock,
    busy,
    failure,
    outcome,
  ];
}
