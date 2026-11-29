part of 'profile_upload_bloc.dart';

sealed class ProfileUploadEvent {
  const ProfileUploadEvent();
}

class ProfilePhotoSelected extends ProfileUploadEvent {
  const ProfilePhotoSelected({required this.bytes, required this.contentType});
  final List<int> bytes;
  final String contentType;
}
