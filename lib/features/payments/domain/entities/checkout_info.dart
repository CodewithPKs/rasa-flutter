import 'package:equatable/equatable.dart';

/// What the backend returns from POST /payments/checkout: the Razorpay order to
/// collect against, plus whether the server is live or in dev-stub mode.
class CheckoutInfo extends Equatable {
  const CheckoutInfo({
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

  /// In dev-stub mode the server echoes a fake payment id so the client can
  /// verify without opening a real sheet.
  final String? devPaymentId;

  @override
  List<Object?> get props => [razorpayOrderId, amountMinor, live];
}

/// What a checkout is for.
enum PaymentPurpose {
  spaBooking,
  eventTicket,
  subscription,
  eventOrganiser,
  stayBooking,
}

extension PaymentPurposeApi on PaymentPurpose {
  String get api => switch (this) {
    PaymentPurpose.spaBooking => 'spa_booking',
    PaymentPurpose.eventTicket => 'event_ticket',
    PaymentPurpose.subscription => 'subscription',
    PaymentPurpose.eventOrganiser => 'event_organiser',
    PaymentPurpose.stayBooking => 'stay_booking',
  };
}
