part of 'listing_editor_bloc.dart';

const kMaxStayPhotos = 12;

class ListingEditorState extends Equatable {
  const ListingEditorState({
    this.stayId,
    this.status,
    this.draft = const StayDraft(),
    this.blockedDates = const [],
    this.moderationNote = '',
    this.uploading = 0,
    this.locating = false,
    this.pinnedByGps = false,
    this.busy = false,
    this.notice = '',
    this.tick = 0,
    this.savedTick = 0,
    this.verifyTick = 0,
  });

  /// Null until the first save creates the listing.
  final String? stayId;
  final StayListingStatus? status;
  final StayDraft draft;
  final List<NightRange> blockedDates;
  final String moderationNote;

  /// Photos still uploading.
  final int uploading;
  final bool locating;

  /// The pin came from the phone's GPS (not just the city centre).
  final bool pinnedByGps;
  final bool busy;

  /// One-shot message; [tick] changes every time.
  final String notice;
  final int tick;

  /// One-shot: saved/published (the host home reloads).
  final int savedTick;

  /// One-shot: publishing needs the host's verification first.
  final int verifyTick;

  bool get isNew => stayId == null;

  ListingEditorState copyWith({
    String? Function()? stayId,
    StayListingStatus? Function()? status,
    StayDraft? draft,
    List<NightRange>? blockedDates,
    String? moderationNote,
    int? uploading,
    bool? locating,
    bool? pinnedByGps,
    bool? busy,
    String? notice,
    int? tick,
    int? savedTick,
    int? verifyTick,
  }) => ListingEditorState(
    stayId: stayId != null ? stayId() : this.stayId,
    status: status != null ? status() : this.status,
    draft: draft ?? this.draft,
    blockedDates: blockedDates ?? this.blockedDates,
    moderationNote: moderationNote ?? this.moderationNote,
    uploading: uploading ?? this.uploading,
    locating: locating ?? this.locating,
    pinnedByGps: pinnedByGps ?? this.pinnedByGps,
    busy: busy ?? this.busy,
    notice: notice ?? this.notice,
    tick: tick ?? this.tick,
    savedTick: savedTick ?? this.savedTick,
    verifyTick: verifyTick ?? this.verifyTick,
  );

  @override
  List<Object?> get props => [
    stayId,
    status,
    draft,
    blockedDates,
    moderationNote,
    uploading,
    locating,
    pinnedByGps,
    busy,
    notice,
    tick,
    savedTick,
    verifyTick,
  ];
}
