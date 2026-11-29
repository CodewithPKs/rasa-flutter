import 'package:rasa/core/app/api/api_response.dart';
import 'package:rasa/core/app/exceptions/api_exceptions.dart';
import 'package:rasa/core/app/exceptions/app_exceptions.dart' show AppException;
import 'package:rasa/core/services/networking/networking.dart';
import 'package:rasa/core/utils/api_error.dart';

import '../models/checkout_info_model.dart';

abstract interface class PaymentRemoteDataSource {
  Future<CheckoutInfoModel> checkout({
    required String purpose,
    String? referenceId,
    String? plan,
  });

  Future<void> verify({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  });
}

class PaymentRemoteDataSourceImpl implements PaymentRemoteDataSource {
  PaymentRemoteDataSourceImpl({required Networking networking})
    : _net = networking;
  final Networking _net;

  @override
  Future<CheckoutInfoModel> checkout({
    required String purpose,
    String? referenceId,
    String? plan,
  }) async {
    final Object? res;
    try {
      res = await _net.postAPICall(
        endpoint: '/payments/checkout',
        data: {'purpose': purpose, 'referenceId': ?referenceId, 'plan': ?plan},
      );
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }
    if (res is SuccessResponse) {
      final d = res.data;
      return CheckoutInfoModel.fromJson(
        d is Map<String, dynamic> ? d : const {},
      );
    }
    if (res is ErrorResponse) throw serverExceptionFrom(res);
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }

  @override
  Future<void> verify({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    final Object? res;
    try {
      res = await _net.postAPICall(
        endpoint: '/payments/verify',
        data: {
          'razorpayOrderId': razorpayOrderId,
          'razorpayPaymentId': razorpayPaymentId,
          'razorpaySignature': razorpaySignature,
        },
      );
    } on AppException catch (e) {
      throw ConnectionException(e.toString());
    }
    if (res is SuccessResponse) return;
    if (res is ErrorResponse) throw serverExceptionFrom(res);
    throw const ServerException(code: 'INVALID_RESPONSE', status: 0);
  }
}
