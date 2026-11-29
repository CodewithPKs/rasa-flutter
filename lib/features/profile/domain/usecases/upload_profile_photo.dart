import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../repositories/profile_media_repository.dart';

class UploadProfilePhoto implements UseCase<String, UploadPhotoParams> {
  const UploadProfilePhoto(this._r);
  final ProfileMediaRepository _r;
  @override
  Future<Either<Failure, String>> call(UploadPhotoParams p) =>
      _r.uploadProfilePhoto(bytes: p.bytes, contentType: p.contentType);
}

class UploadPhotoParams extends Equatable {
  const UploadPhotoParams({required this.bytes, required this.contentType});
  final List<int> bytes;
  final String contentType;
  @override
  List<Object?> get props => [contentType, bytes.length];
}
