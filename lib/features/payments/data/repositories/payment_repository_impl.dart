import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/failure.dart';

import '../../domain/entities/checkout_info.dart';
import '../../domain/repositories/payment_repository.dart';
import '../datasources/payment_remote_data_source.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  PaymentRepositoryImpl({required PaymentRemoteDataSource remote})
    : _remote = remote;
  final PaymentRemoteDataSource _remote;

  @override
  Future<Either<Failure, CheckoutInfo>> checkout({
    required PaymentPurpose purpose,
    String? referenceId,
    String? plan,
  }) async {
    try {
      final m = await _remote.checkout(
        purpose: purpose.api,
        referenceId: referenceId,
        plan: plan,
      );
      return Right(m.toEntity());
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          errorCode: e.code,
          message: e.detail ?? 'Payment could not start.',
          code: e.status,
        ),
      );
    } on ConnectionException {
      return Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> verify({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    try {
      await _remote.verify(
        razorpayOrderId: razorpayOrderId,
        razorpayPaymentId: razorpayPaymentId,
        razorpaySignature: razorpaySignature,
      );
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          errorCode: e.code,
          message: e.detail ?? 'Payment verification failed.',
          code: e.status,
        ),
      );
    } on ConnectionException {
      return Left(NetworkFailure());
    }
  }
}
