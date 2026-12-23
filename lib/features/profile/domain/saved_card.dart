/// Tarjeta guardada. A propósito no tiene número completo ni CVV: esos datos
/// van directo a la pasarela de pago y nunca se guardan en la app.
class SavedCard {
  const SavedCard({
    required this.id,
    required this.brand,
    required this.last4,
    required this.expiry,
    this.kind,
  });

  final String id;
  final String brand;
  final String last4;

  /// "08/28"
  final String expiry;

  /// "Débito" o "Crédito", si se sabe.
  final String? kind;

  String get label => '$brand ···· $last4';
  String get detail => [?kind, 'vence $expiry'].join(' · ');
}

/// Reglas para revisar una tarjeta antes de enviarla a la pasarela.
abstract final class CardRules {
  static String? brandOf(String number) {
    final two = int.tryParse(number.length < 2 ? '' : number.substring(0, 2));
    final four = int.tryParse(number.length < 4 ? '' : number.substring(0, 4));
    if (number.startsWith('4')) return 'Visa';
    if (two == 34 || two == 37) return 'Amex';
    if (two == 36 || two == 38 || two == 30) return 'Diners';
    if (two != null && two >= 51 && two <= 55) return 'Mastercard';
    if (four != null && four >= 2221 && four <= 2720) return 'Mastercard';
    return null;
  }

  static bool isValidNumber(String number) {
    final length = switch (brandOf(number)) {
      'Amex' => number.length == 15,
      'Diners' => number.length == 14,
      'Visa' || 'Mastercard' => number.length == 16,
      _ => false,
    };
    return length && _luhn(number);
  }

  /// Dígito de control: detecta casi cualquier número mal escrito.
  static bool _luhn(String number) {
    var sum = 0;
    for (var i = 0; i < number.length; i++) {
      var digit = int.parse(number[number.length - 1 - i]);
      if (i.isOdd) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }
      sum += digit;
    }
    return sum % 10 == 0;
  }

  /// Vale hasta el último día del mes impreso.
  static bool isValidExpiry(String expiry, {DateTime? now}) {
    final match = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(expiry);
    if (match == null) return false;
    final month = int.parse(match[1]!);
    if (month < 1 || month > 12) return false;
    final end = DateTime(2000 + int.parse(match[2]!), month + 1);
    return end.isAfter(now ?? DateTime.now());
  }

  static bool isValidCvv(String cvv, String number) =>
      cvv.length == (brandOf(number) == 'Amex' ? 4 : 3);
}
