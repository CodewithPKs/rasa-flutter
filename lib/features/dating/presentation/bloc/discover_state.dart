part of 'discover_bloc.dart';

enum DiscoverStatus { initial, loading, ready, failure }

class DiscoverState extends Equatable {
  const DiscoverState({
    this.status = DiscoverStatus.initial,
    this.profiles = const [],
    this.index = 0,
    this.failure,
    this.matchedProfile,
    this.matchedConversationId,
    this.matchTick = 0,
  });

  final DiscoverStatus status;
  final List<DiscoverProfile> profiles;
  final int index;
  final Failure? failure;

  /// One-shot: the profile just matched; [matchTick] changes each time so the
  /// UI listener fires even on consecutive matches.
  final DiscoverProfile? matchedProfile;
  final String? matchedConversationId;
  final int matchTick;

  DiscoverProfile? get current =>
      index < profiles.length ? profiles[index] : null;
  DiscoverProfile? get next =>
      index + 1 < profiles.length ? profiles[index + 1] : null;
  bool get exhausted => status == DiscoverStatus.ready && current == null;

  DiscoverState copyWith({
    DiscoverStatus? status,
    List<DiscoverProfile>? profiles,
    int? index,
    Failure? Function()? failure,
    DiscoverProfile? Function()? matchedProfile,
    String? Function()? matchedConversationId,
    int? matchTick,
  }) {
    return DiscoverState(
      status: status ?? this.status,
      profiles: profiles ?? this.profiles,
      index: index ?? this.index,
      failure: failure != null ? failure() : this.failure,
      matchedProfile: matchedProfile != null
          ? matchedProfile()
          : this.matchedProfile,
      matchedConversationId: matchedConversationId != null
          ? matchedConversationId()
          : this.matchedConversationId,
      matchTick: matchTick ?? this.matchTick,
    );
  }

  @override
  List<Object?> get props => [
    status,
    profiles,
    index,
    failure,
    matchedProfile,
    matchedConversationId,
    matchTick,
  ];
}
