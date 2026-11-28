import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/usecases/usecase.dart';

import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class VerifyOtp implements UseCase<AuthSession, VerifyOtpParams> {
  const VerifyOtp(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, AuthSession>> call(VerifyOtpParams params) {
    return _repository.verifyOtp(
      phone: params.phone,
      code: params.code,
      ageConfirmed: params.ageConfirmed,
    );
  }
}

class VerifyOtpParams extends Equatable {
  const VerifyOtpParams({
    required this.phone,
    required this.code,
    required this.ageConfirmed,
  });

  final String phone;
  final String code;
  final bool ageConfirmed;

  @override
  List<Object?> get props => [phone, code, ageConfirmed];
}
