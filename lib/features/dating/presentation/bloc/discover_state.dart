part of 'discover_bloc.dart';

/// needsProfile = your own profile isn't complete yet → show the gate.
enum DiscoverStatus { initial, loading, needsProfile, ready, failure }

class DiscoverState extends Equatable {
  const DiscoverState({
    this.status = DiscoverStatus.initial,
    this.profiles = const [],
    this.index = 0,
    this.failure,
    this.matchedProfile,
    this.matchedConversationId,
    this.matchTick = 0,
    this.completion = 0,
    this.missing = const [],
    this.city,
    this.notice,
    this.noticeUpsell = false,
    this.noticeTick = 0,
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

  /// Your own profile's completion (0–100) and what's still missing.
  final int completion;
  final List<String> missing;

  /// The city the deck was loaded for (people there come first).
  final String? city;

  /// One-shot failure to tell the user about (e.g. today's likes are used
  /// up); the page turns it into words. [noticeUpsell] means Rasa Plus would
  /// lift it. [noticeTick] changes every time.
  final Failure? notice;
  final bool noticeUpsell;
  final int noticeTick;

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
    int? completion,
    List<String>? missing,
    String? Function()? city,
    Failure? Function()? notice,
    bool? noticeUpsell,
    int? noticeTick,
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
      completion: completion ?? this.completion,
      missing: missing ?? this.missing,
      city: city != null ? city() : this.city,
      notice: notice != null ? notice() : this.notice,
      noticeUpsell: noticeUpsell ?? this.noticeUpsell,
      noticeTick: noticeTick ?? this.noticeTick,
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
    completion,
    missing,
    city,
    notice,
    noticeUpsell,
    noticeTick,
  ];
}
