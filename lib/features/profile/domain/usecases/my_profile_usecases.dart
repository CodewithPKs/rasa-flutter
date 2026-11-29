import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/my_profile.dart';
import '../repositories/my_profile_repository.dart';

class GetMyProfile implements UseCase<MyProfile?, NoParams> {
  const GetMyProfile(this._r);
  final MyProfileRepository _r;
  @override
  Future<Either<Failure, MyProfile?>> call(NoParams _) => _r.mine();
}

class SaveMyProfile implements UseCase<MyProfile, MyProfile> {
  const SaveMyProfile(this._r);
  final MyProfileRepository _r;
  @override
  Future<Either<Failure, MyProfile>> call(MyProfile profile) =>
      _r.save(profile);
}
