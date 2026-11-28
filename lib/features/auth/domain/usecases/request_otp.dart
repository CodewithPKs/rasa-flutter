import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../repositories/auth_repository.dart';

class RequestOtp implements UseCase<String?, RequestOtpParams> {
  const RequestOtp(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, String?>> call(RequestOtpParams params) {
    return _repository.requestOtp(params.phone);
  }
}

class RequestOtpParams extends Equatable {
  const RequestOtpParams({required this.phone});

  final String phone;

  @override
  List<Object?> get props => [phone];
}
