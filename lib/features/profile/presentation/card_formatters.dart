import 'package:flutter/services.dart';

/// "4417123456789012" → "4417 1234 5678 9012"
class CardNumberFormatter extends TextInputFormatter {
  const CardNumberFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => _regroup(newValue, max: 16, size: 4, separator: ' ');
}

/// "0828" → "08/28"
class CardExpiryFormatter extends TextInputFormatter {
  const CardExpiryFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => _regroup(newValue, max: 4, size: 2, separator: '/');
}

/// Separa los dígitos en grupos y deja el cursor donde estaba.
TextEditingValue _regroup(
  TextEditingValue value, {
  required int max,
  required int size,
  required String separator,
}) {
  String digitsOf(String s) => s.replaceAll(RegExp(r'\D'), '');

  var digits = digitsOf(value.text);
  if (digits.length > max) digits = digits.substring(0, max);

  final end = value.selection.end;
  final before = end < 0
      ? digits.length
      : digitsOf(value.text.substring(0, end)).length.clamp(0, digits.length);

  final text = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && i % size == 0) text.write(separator);
    text.write(digits[i]);
  }
  final separators = before == 0 ? 0 : (before - 1) ~/ size;

  return TextEditingValue(
    text: '$text',
    selection: TextSelection.collapsed(offset: before + separators),
  );
}
