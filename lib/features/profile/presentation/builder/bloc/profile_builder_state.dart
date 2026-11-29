part of 'profile_builder_bloc.dart';

enum BuilderStatus { loading, ready, saving, saved }

class BuilderState extends Equatable {
  const BuilderState({
    this.status = BuilderStatus.loading,
    this.draft = const MyProfile(),
    this.step = 0,
    this.uploading = false,
    this.failure,
    this.tick = 0,
  });

  /// Basics · Photos · About · Vibes · Prompts.
  static const int lastStep = 4;

  final BuilderStatus status;
  final MyProfile draft;
  final int step;
  final bool uploading;
  final Failure? failure;
  final int tick;

  /// Whether the current step is filled enough to move on.
  bool get stepValid => switch (step) {
    0 => draft.hasBasics,
    1 => draft.hasPhoto,
    2 => draft.hasBio,
    3 => draft.hasInterests,
    _ => true,
  };

  BuilderState copyWith({
    BuilderStatus? status,
    MyProfile? draft,
    int? step,
    bool? uploading,
    Failure? Function()? failure,
    int? tick,
  }) {
    return BuilderState(
      status: status ?? this.status,
      draft: draft ?? this.draft,
      step: step ?? this.step,
      uploading: uploading ?? this.uploading,
      failure: failure != null ? failure() : this.failure,
      tick: tick ?? this.tick,
    );
  }

  @override
  List<Object?> get props => [status, draft, step, uploading, failure, tick];
}
