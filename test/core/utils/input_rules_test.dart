import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/utils/input_rules.dart';

void main() {
  /// What the field holds after [text] is typed or pasted into it.
  String typed(TextInputFormatter formatter, String text) => formatter
      .formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        ),
      )
      .text;

  test('an Indian mobile is ten digits from 6 to 9, however written', () {
    for (final ok in [
      '9876543210',
      '+91 98765 43210',
      '098765-43210',
      '6000000000',
    ]) {
      expect(InputRules.isIndianMobile(ok), isTrue, reason: ok);
    }
    for (final bad in ['', '987654321', '1234567890', '98765432101', 'abc']) {
      expect(InputRules.isIndianMobile(bad), isFalse, reason: bad);
    }
  });

  test('other countries only need a plausible length', () {
    expect(InputRules.isNationalNumber('91', '1234567890'), isFalse);
    expect(InputRules.isNationalNumber('971', '501234567'), isTrue);
    expect(InputRules.isNationalNumber('971', '501'), isFalse);
    expect(InputRules.isPhone('+971501234567'), isTrue);
    expect(InputRules.isPhone('+919876543210'), isTrue);
    expect(InputRules.isPhone('+911234567890'), isFalse);
    expect(InputRules.isPhone('501234567'), isFalse);
  });

  test('phone fields keep digits and drop a pasted +91 or 0', () {
    expect(typed(InputRules.indianPhone, '+91 98765 43210'), '9876543210');
    expect(typed(InputRules.indianPhone, '98a7.6'), '9876');
    expect(typed(InputRules.phone, '098765 43210'), '9876543210');
    expect(typed(InputRules.phone, '98765432109'), '9876543210');
    expect(typed(InputRules.phone, '+91 98765 432109'), '+919876543210');
    expect(typed(InputRules.phone, '+971 50 abc 123'), '+97150123');
  });

  test('names take letters of any script, never digits', () {
    expect(
      typed(InputRules.name, "Anne-Marie D'Souza 2"),
      "Anne-Marie D'Souza ",
    );
    expect(typed(InputRules.name, 'प्रिया1'), 'प्रिया');
  });

  test('UPI IDs take no spaces', () {
    expect(typed(InputRules.upiId, 'priya s@ok axis'), 'priyas@okaxis');
  });
}
