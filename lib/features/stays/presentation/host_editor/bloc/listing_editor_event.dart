part of 'listing_editor_bloc.dart';

sealed class ListingEditorEvent {
  const ListingEditorEvent();
}

/// Start editing [listing], or a new one from [fresh] (e.g. city prefilled).
class EditorStarted extends ListingEditorEvent {
  const EditorStarted({this.listing, this.fresh = const StayDraft()});
  final HostListing? listing;
  final StayDraft fresh;
}

/// Any field changed; the page builds the new draft with copyWith.
class DraftChanged extends ListingEditorEvent {
  const DraftChanged(this.draft);
  final StayDraft draft;
}

class PhotoPicked extends ListingEditorEvent {
  const PhotoPicked(this.bytes, this.contentType);
  final List<int> bytes;
  final String contentType;
}

class PhotoRemoved extends ListingEditorEvent {
  const PhotoRemoved(this.url);
  final String url;
}

/// Pin the home where the host is standing now.
class UseMyLocationPressed extends ListingEditorEvent {
  const UseMyLocationPressed();
}

class BlockedDatesChanged extends ListingEditorEvent {
  const BlockedDatesChanged(this.ranges);
  final List<NightRange> ranges;
}

class EditorSavePressed extends ListingEditorEvent {
  const EditorSavePressed();
}

class EditorPublishPressed extends ListingEditorEvent {
  const EditorPublishPressed();
}
