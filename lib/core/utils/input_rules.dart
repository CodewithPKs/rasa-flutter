import 'package:flutter/services.dart';

/// What the app accepts in its inputs. The `is…` checks are for blocs and
/// validators; the formatters stop wrong characters as they are typed.
abstract final class InputRules {
  static const int indianMobileLength = 10;

  static final _notDigit = RegExp(r'\D');
  static final _indianMobile = RegExp(r'^[6-9]\d{9}$');

  /// The ten digits of an Indian number, however it was written:
  /// `+91 98765 43210`, `098765 43210`, `98765-43210`.
  static String indianDigits(String text) {
    final digits = text.replaceAll(_notDigit, '');
    if (digits.length == 12 && digits.startsWith('91')) {
      return digits.substring(2);
    }
    if (digits.length == 11 && digits.startsWith('0')) {
      return digits.substring(1);
    }
    return digits;
  }

  /// Ten digits starting with 6, 7, 8 or 9.
  static bool isIndianMobile(String text) =>
      _indianMobile.hasMatch(indianDigits(text));

  /// A number typed after the country's [dialCode] ("91", "971").
  static bool isNationalNumber(String dialCode, String text) {
    if (dialCode == '91') return isIndianMobile(text);
    final length = text.replaceAll(_notDigit, '').length;
    return length >= 6 && length + dialCode.length <= 15;
  }

  /// An Indian mobile, or a foreign number written with `+` and its country
  /// code.
  static bool isPhone(String text) {
    final t = text.trim();
    if (t.startsWith('+') && !t.startsWith('+91')) {
      final length = t.replaceAll(_notDigit, '').length;
      return length >= 8 && length <= 15;
    }
    return isIndianMobile(t);
  }

  static final TextInputFormatter digits =
      FilteringTextInputFormatter.digitsOnly;

  /// Letters of any script, spaces and the marks names use. No digits.
  static final TextInputFormatter name = FilteringTextInputFormatter.allow(
    RegExp(r"[\p{L}\p{M} .'’\-]", unicode: true),
  );

  static final TextInputFormatter lettersAndDigits =
      FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]'));

  static final TextInputFormatter upiId = FilteringTextInputFormatter.allow(
    RegExp(r'[A-Za-z0-9._@\-]'),
  );

  /// Digits only; a pasted or autofilled `+91…` or `0…` loses its prefix.
  static final TextInputFormatter indianPhone = _rewrite(indianDigits);

  /// Digits with one optional `+` in front, at most 15 digits. An Indian
  /// number without the `+` stops at ten.
  static final TextInputFormatter phone = _rewrite((text) {
    if (text.trimLeft().startsWith('+')) {
      final digits = text.replaceAll(_notDigit, '');
      // +91 and ten digits, or any other country's fifteen at most.
      final max = digits.startsWith('91') ? 12 : 15;
      return '+${digits.length > max ? digits.substring(0, max) : digits}';
    }
    final digits = indianDigits(text);
    return digits.length > indianMobileLength
        ? digits.substring(0, indianMobileLength)
        : digits;
  });

  static TextInputFormatter _rewrite(String Function(String) clean) =>
      TextInputFormatter.withFunction((_, next) {
        final text = clean(next.text);
        if (text == next.text) return next;
        // Keep the cursor the same distance from the end.
        final fromEnd = next.text.length - next.selection.end;
        return TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(
            offset: (text.length - fromEnd).clamp(0, text.length),
          ),
        );
      });
}
