import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/features/payments/data/models/checkout_info_model.dart';

void main() {
  test('CheckoutInfoModel parses a live checkout', () {
    final m = CheckoutInfoModel.fromJson(const {
      'razorpayOrderId': 'order_abc',
      'amountMinor': 176882,
      'currency': 'INR',
      'keyId': 'rzp_test_x',
      'live': true,
    });
    final e = m.toEntity();
    expect(e.razorpayOrderId, 'order_abc');
    expect(e.amountMinor, 176882);
    expect(e.live, true);
    expect(e.devPaymentId, isNull);
  });

  test('CheckoutInfoModel extracts the dev payment id in stub mode', () {
    final m = CheckoutInfoModel.fromJson(const {
      'razorpayOrderId': 'order_dev_1',
      'amountMinor': 4900,
      'keyId': '',
      'live': false,
      'dev': {'razorpayPaymentId': 'pay_dev_1'},
    });
    final e = m.toEntity();
    expect(e.live, false);
    expect(e.devPaymentId, 'pay_dev_1');
  });
}
