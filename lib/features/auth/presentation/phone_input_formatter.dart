import 'package:flutter/services.dart';

/// Escribe el celular como "987 654 321" y acepta números pegados con +51.
class PhoneInputFormatter extends TextInputFormatter {
  const PhoneInputFormatter();

  static String digitsOf(String value) => value.replaceAll(RegExp(r'\D'), '');

  static String format(String digits) {
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 3 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return '$buffer';
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = digitsOf(newValue.text);
    final end = newValue.selection.end;
    var beforeCursor = end < 0
        ? digits.length
        : digitsOf(newValue.text.substring(0, end)).length;

    if (digits.length == 11 && digits.startsWith('51')) {
      digits = digits.substring(2);
      beforeCursor -= 2;
    }
    if (digits.length > 9) digits = digits.substring(0, 9);
    beforeCursor = beforeCursor.clamp(0, digits.length);

    final spaces = beforeCursor == 0 ? 0 : (beforeCursor - 1) ~/ 3;

    return TextEditingValue(
      text: format(digits),
      selection: TextSelection.collapsed(offset: beforeCursor + spaces),
    );
  }
}
