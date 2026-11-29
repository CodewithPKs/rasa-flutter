import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';

import '../entities/my_profile.dart';

abstract interface class MyProfileRepository {
  /// The signed-in user's profile, or `null` if they haven't made one yet.
  Future<Either<Failure, MyProfile?>> mine();

  /// Create or update the profile; returns it as saved (with discoverability).
  Future<Either<Failure, MyProfile>> save(MyProfile profile);
}
