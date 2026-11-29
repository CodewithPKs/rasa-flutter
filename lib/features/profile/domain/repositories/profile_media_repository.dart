import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

abstract interface class ProfileMediaRepository {
  /// Uploads [bytes] to R2 and returns the public URL of the stored image.
  Future<Either<Failure, String>> uploadProfilePhoto({
    required List<int> bytes,
    required String contentType,
  });
}
