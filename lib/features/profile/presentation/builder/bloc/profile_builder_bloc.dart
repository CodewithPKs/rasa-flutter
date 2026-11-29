import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../../../domain/entities/my_profile.dart';
import '../../../domain/usecases/my_profile_usecases.dart';
import '../../../domain/usecases/upload_profile_photo.dart';

part 'profile_builder_event.dart';
part 'profile_builder_state.dart';

/// Owns the step-by-step profile builder: loads the existing profile, edits a
/// draft, uploads photos to R2 as they're picked, and saves at the end.
class ProfileBuilderBloc extends Bloc<BuilderEvent, BuilderState> {
  ProfileBuilderBloc({
    required GetMyProfile getMyProfile,
    required SaveMyProfile saveMyProfile,
    required UploadProfilePhoto uploadPhoto,
  }) : _get = getMyProfile,
       _save = saveMyProfile,
       _upload = uploadPhoto,
       super(const BuilderState()) {
    on<BuilderStarted>(_onStarted);
    on<BuilderStepTo>(
      (e, emit) =>
          emit(state.copyWith(step: e.step.clamp(0, BuilderState.lastStep))),
    );
    on<BuilderNameChanged>(
      (e, emit) =>
          emit(state.copyWith(draft: state.draft.copyWith(name: e.name))),
    );
    on<BuilderDobChanged>(
      (e, emit) =>
          emit(state.copyWith(draft: state.draft.copyWith(dob: () => e.dob))),
    );
    on<BuilderGenderChanged>(
      (e, emit) => emit(
        state.copyWith(draft: state.draft.copyWith(gender: () => e.gender)),
      ),
    );
    on<BuilderShowMeChanged>(
      (e, emit) =>
          emit(state.copyWith(draft: state.draft.copyWith(showMe: e.showMe))),
    );
    on<BuilderBioChanged>(
      (e, emit) =>
          emit(state.copyWith(draft: state.draft.copyWith(bio: e.bio))),
    );
    on<BuilderJobChanged>(
      (e, emit) =>
          emit(state.copyWith(draft: state.draft.copyWith(job: e.job))),
    );
    on<BuilderVibeToggled>(_onVibe);
    on<BuilderPromptPicked>(_onPromptPicked);
    on<BuilderPromptAnswered>(_onPromptAnswered);
    on<BuilderPromptRemoved>(_onPromptRemoved);
    on<BuilderPhotoAdded>(_onPhotoAdded);
    on<BuilderPhotoRemoved>(_onPhotoRemoved);
    on<BuilderSaveRequested>(_onSave);
  }

  final GetMyProfile _get;
  final SaveMyProfile _save;
  final UploadProfilePhoto _upload;

  Future<void> _onStarted(BuilderStarted e, Emitter<BuilderState> emit) async {
    emit(state.copyWith(status: BuilderStatus.loading));
    final res = await _get(const NoParams());
    res.match(
      (f) => emit(
        state.copyWith(
          status: BuilderStatus.ready,
          failure: () => f,
          tick: state.tick + 1,
        ),
      ),
      (p) => emit(
        state.copyWith(
          status: BuilderStatus.ready,
          draft: p ?? const MyProfile(),
        ),
      ),
    );
  }

  void _onVibe(BuilderVibeToggled e, Emitter<BuilderState> emit) {
    final v = [...state.draft.interests];
    if (v.contains(e.vibe)) {
      v.remove(e.vibe);
    } else if (v.length < MyProfile.maxInterests) {
      v.add(e.vibe);
    }
    emit(state.copyWith(draft: state.draft.copyWith(interests: v)));
  }

  void _onPromptPicked(BuilderPromptPicked e, Emitter<BuilderState> emit) {
    final p = [...state.draft.prompts];
    final taken = p.any((x) => x.question == e.question);
    if (taken || p.length >= MyProfile.maxPrompts) return;
    p.add(PromptAnswer(question: e.question, answer: ''));
    emit(state.copyWith(draft: state.draft.copyWith(prompts: p)));
  }

  void _onPromptAnswered(BuilderPromptAnswered e, Emitter<BuilderState> emit) {
    final p = [...state.draft.prompts];
    if (e.index < 0 || e.index >= p.length) return;
    p[e.index] = PromptAnswer(question: p[e.index].question, answer: e.answer);
    emit(state.copyWith(draft: state.draft.copyWith(prompts: p)));
  }

  void _onPromptRemoved(BuilderPromptRemoved e, Emitter<BuilderState> emit) {
    final p = [...state.draft.prompts];
    if (e.index < 0 || e.index >= p.length) return;
    p.removeAt(e.index);
    emit(state.copyWith(draft: state.draft.copyWith(prompts: p)));
  }

  Future<void> _onPhotoAdded(
    BuilderPhotoAdded e,
    Emitter<BuilderState> emit,
  ) async {
    if (state.draft.photos.length >= MyProfile.maxPhotos) return;
    emit(state.copyWith(uploading: true));
    final res = await _upload(
      UploadPhotoParams(bytes: e.bytes, contentType: e.contentType),
    );
    res.match(
      (f) => emit(
        state.copyWith(
          uploading: false,
          failure: () => f,
          tick: state.tick + 1,
        ),
      ),
      (url) => emit(
        state.copyWith(
          uploading: false,
          draft: state.draft.copyWith(photos: [...state.draft.photos, url]),
        ),
      ),
    );
  }

  void _onPhotoRemoved(BuilderPhotoRemoved e, Emitter<BuilderState> emit) {
    final ph = [...state.draft.photos];
    if (e.index < 0 || e.index >= ph.length) return;
    ph.removeAt(e.index);
    emit(state.copyWith(draft: state.draft.copyWith(photos: ph)));
  }

  Future<void> _onSave(
    BuilderSaveRequested e,
    Emitter<BuilderState> emit,
  ) async {
    if (!state.draft.hasBasics) {
      emit(
        state.copyWith(
          step: 0,
          failure: () => Failure(
            message:
                'Basics pehle bhar do — naam, birthday (18+) aur gender 🙏',
          ),
          tick: state.tick + 1,
        ),
      );
      return;
    }
    emit(state.copyWith(status: BuilderStatus.saving, failure: () => null));
    final res = await _save(state.draft);
    res.match(
      (f) => emit(
        state.copyWith(
          status: BuilderStatus.ready,
          failure: () => f,
          tick: state.tick + 1,
        ),
      ),
      (saved) => emit(
        state.copyWith(
          status: BuilderStatus.saved,
          draft: saved,
          tick: state.tick + 1,
        ),
      ),
    );
  }
}
