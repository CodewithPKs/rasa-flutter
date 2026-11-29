part of 'profile_upload_bloc.dart';

enum UploadStatus { idle, uploading, success, failed }

class ProfileUploadState extends Equatable {
  const ProfileUploadState({
    this.status = UploadStatus.idle,
    this.photoUrl,
    this.failure,
  });

  final UploadStatus status;
  final String? photoUrl;
  final Failure? failure;

  ProfileUploadState copyWith({
    UploadStatus? status,
    String? Function()? photoUrl,
    Failure? Function()? failure,
  }) {
    return ProfileUploadState(
      status: status ?? this.status,
      photoUrl: photoUrl != null ? photoUrl() : this.photoUrl,
      failure: failure != null ? failure() : this.failure,
    );
  }

  @override
  List<Object?> get props => [status, photoUrl, failure];
}
