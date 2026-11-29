import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/usecases/upload_profile_photo.dart';

part 'profile_upload_event.dart';
part 'profile_upload_state.dart';

class ProfileUploadBloc extends Bloc<ProfileUploadEvent, ProfileUploadState> {
  ProfileUploadBloc({required UploadProfilePhoto uploadPhoto})
    : _upload = uploadPhoto,
      super(const ProfileUploadState()) {
    on<ProfilePhotoSelected>(_onSelected);
  }

  final UploadProfilePhoto _upload;

  Future<void> _onSelected(
    ProfilePhotoSelected e,
    Emitter<ProfileUploadState> emit,
  ) async {
    emit(state.copyWith(status: UploadStatus.uploading, failure: () => null));
    final res = await _upload(
      UploadPhotoParams(bytes: e.bytes, contentType: e.contentType),
    );
    res.match(
      (f) =>
          emit(state.copyWith(status: UploadStatus.failed, failure: () => f)),
      (url) => emit(
        state.copyWith(status: UploadStatus.success, photoUrl: () => url),
      ),
    );
  }
}
