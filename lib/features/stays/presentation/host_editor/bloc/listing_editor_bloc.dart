import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../../domain/entities/stay_entities.dart';
import '../../../domain/usecases/stays_usecases.dart';

part 'listing_editor_event.dart';
part 'listing_editor_state.dart';

/// Create or edit one listing: details, photos, pin, then save / publish.
class ListingEditorBloc extends Bloc<ListingEditorEvent, ListingEditorState> {
  ListingEditorBloc({
    required SaveListing saveListing,
    required PublishListing publishListing,
    required UploadStayPhoto uploadPhoto,
    required GetCurrentPosition currentPosition,
    required SetBlockedDates setBlockedDates,
  }) : _save = saveListing,
       _publish = publishListing,
       _upload = uploadPhoto,
       _position = currentPosition,
       _setBlocked = setBlockedDates,
       super(const ListingEditorState()) {
    on<EditorStarted>(
      (e, emit) => emit(
        ListingEditorState(
          stayId: e.listing?.id,
          status: e.listing?.status,
          draft: e.listing?.draft ?? e.fresh,
          blockedDates: e.listing?.blockedDates ?? const [],
          moderationNote: e.listing?.moderationNote ?? '',
        ),
      ),
    );
    on<DraftChanged>((e, emit) => emit(state.copyWith(draft: e.draft)));
    on<PhotoPicked>(_onPhoto);
    on<PhotoRemoved>(
      (e, emit) => emit(
        state.copyWith(
          draft: state.draft.copyWith(
            photos: [...state.draft.photos]..remove(e.url),
          ),
        ),
      ),
    );
    on<UseMyLocationPressed>(_onLocate);
    on<BlockedDatesChanged>(_onBlocked);
    on<EditorSavePressed>((e, emit) => _saveThen(emit, publish: false));
    on<EditorPublishPressed>((e, emit) => _saveThen(emit, publish: true));
  }

  final SaveListing _save;
  final PublishListing _publish;
  final UploadStayPhoto _upload;
  final GetCurrentPosition _position;
  final SetBlockedDates _setBlocked;

  ListingEditorState _notice(ListingEditorNotice notice, [Failure? failure]) =>
      state.copyWith(
        busy: false,
        notice: notice,
        noticeFailure: () => failure,
        tick: state.tick + 1,
      );

  Future<void> _onPhoto(PhotoPicked e, Emitter<ListingEditorState> emit) async {
    if (state.draft.photos.length >= kMaxStayPhotos) return;
    emit(state.copyWith(uploading: state.uploading + 1));
    final res = await _upload(PhotoParams(e.bytes, e.contentType));
    res.match(
      (f) => emit(
        state.copyWith(
          uploading: state.uploading - 1,
          notice: ListingEditorNotice.photoFailed,
          noticeFailure: () => f,
          tick: state.tick + 1,
        ),
      ),
      (url) => emit(
        state.copyWith(
          uploading: state.uploading - 1,
          draft: state.draft.copyWith(photos: [...state.draft.photos, url]),
        ),
      ),
    );
  }

  Future<void> _onLocate(
    UseMyLocationPressed e,
    Emitter<ListingEditorState> emit,
  ) async {
    emit(state.copyWith(locating: true));
    final res = await _position(const NoParams());
    final pos = res.getOrElse((_) => null);
    if (pos == null) {
      emit(
        state.copyWith(
          locating: false,
          notice: ListingEditorNotice.noLocation,
          noticeFailure: () => null,
          tick: state.tick + 1,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        locating: false,
        pinnedByGps: true,
        draft: state.draft.copyWith(lat: pos.lat, lng: pos.lng),
      ),
    );
  }

  Future<void> _onBlocked(
    BlockedDatesChanged e,
    Emitter<ListingEditorState> emit,
  ) async {
    final id = state.stayId;
    if (id == null) return;
    emit(state.copyWith(busy: true));
    final res = await _setBlocked(BlockedDatesParams(id, e.ranges));
    res.match(
      (f) => emit(_notice(ListingEditorNotice.failed, f)),
      (l) => emit(
        state.copyWith(
          busy: false,
          blockedDates: l.blockedDates,
          notice: ListingEditorNotice.calendarUpdated,
          noticeFailure: () => null,
          tick: state.tick + 1,
        ),
      ),
    );
  }

  Future<void> _saveThen(
    Emitter<ListingEditorState> emit, {
    required bool publish,
  }) async {
    if (state.busy || state.uploading > 0) return;
    // The page words what's missing from `state.draft.missing`.
    if (state.draft.missing.isNotEmpty) {
      emit(_notice(ListingEditorNotice.missingDetails));
      return;
    }
    emit(state.copyWith(busy: true));
    final saved = await _save(
      SaveListingParams(stayId: state.stayId, draft: state.draft),
    );
    final Failure? f = saved.getLeft().toNullable();
    if (f != null) {
      emit(_notice(ListingEditorNotice.failed, f));
      return;
    }
    var listing = saved.getOrElse((_) => throw StateError('unreachable'));
    emit(
      state.copyWith(stayId: () => listing.id, status: () => listing.status),
    );

    if (publish) {
      final pub = await _publish(listing.id);
      final Failure? pf = pub.getLeft().toNullable();
      if (pf != null) {
        final verify =
            pf is ServerFailure && pf.errorCode == 'HOST_VERIFY_REQUIRED';
        emit(
          _notice(ListingEditorNotice.failed, pf).copyWith(
            verifyTick: verify ? state.verifyTick + 1 : state.verifyTick,
          ),
        );
        return;
      }
      listing = pub.getOrElse((_) => throw StateError('unreachable'));
    }

    emit(
      state.copyWith(
        busy: false,
        status: () => listing.status,
        moderationNote: listing.moderationNote,
        savedTick: state.savedTick + 1,
        notice: !publish
            ? ListingEditorNotice.saved
            : listing.status == StayListingStatus.live
            ? ListingEditorNotice.live
            : ListingEditorNotice.inReview,
        noticeFailure: () => null,
        tick: state.tick + 1,
      ),
    );
  }
}
