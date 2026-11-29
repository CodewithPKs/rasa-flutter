import '../../domain/entities/checkout_info.dart';

class CheckoutInfoModel {
  const CheckoutInfoModel({
    required this.razorpayOrderId,
    required this.amountMinor,
    required this.currency,
    required this.keyId,
    required this.live,
    this.devPaymentId,
  });

  final String razorpayOrderId;
  final int amountMinor;
  final String currency;
  final String keyId;
  final bool live;
  final String? devPaymentId;

  factory CheckoutInfoModel.fromJson(Map<String, dynamic> json) {
    final dev = json['dev'];
    return CheckoutInfoModel(
      razorpayOrderId: (json['razorpayOrderId'] ?? '').toString(),
      amountMinor: (json['amountMinor'] as num? ?? 0).toInt(),
      currency: (json['currency'] ?? 'INR').toString(),
      keyId: (json['keyId'] ?? '').toString(),
      live: json['live'] == true,
      devPaymentId: dev is Map ? dev['razorpayPaymentId']?.toString() : null,
    );
  }

  CheckoutInfo toEntity() => CheckoutInfo(
    razorpayOrderId: razorpayOrderId,
    amountMinor: amountMinor,
    currency: currency,
    keyId: keyId,
    live: live,
    devPaymentId: devPaymentId,
  );
}
