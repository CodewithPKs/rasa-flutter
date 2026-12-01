part of 'verify_bloc.dart';

enum VerifyPageStatus { initial, loading, ready, failure }

class VerifyState extends Equatable {
  const VerifyState({
    this.status = VerifyPageStatus.initial,
    this.verification = const Verification(),
    this.challenge,
    this.photoPath,
    this.busy = false,
    this.failure,
  });

  final VerifyPageStatus status;
  final Verification verification;

  /// The pose to copy, once the person pressed Start.
  final SelfieChallenge? challenge;

  /// The selfie just taken, waiting to be sent.
  final String? photoPath;
  final bool busy;
  final Failure? failure;

  VerifyState copyWith({
    VerifyPageStatus? status,
    Verification? verification,
    SelfieChallenge? Function()? challenge,
    String? Function()? photoPath,
    bool? busy,
    Failure? Function()? failure,
  }) {
    return VerifyState(
      status: status ?? this.status,
      verification: verification ?? this.verification,
      challenge: challenge != null ? challenge() : this.challenge,
      photoPath: photoPath != null ? photoPath() : this.photoPath,
      busy: busy ?? this.busy,
      failure: failure != null ? failure() : this.failure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    verification,
    challenge,
    photoPath,
    busy,
    failure,
  ];
}
