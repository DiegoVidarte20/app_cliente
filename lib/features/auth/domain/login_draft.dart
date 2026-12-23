/// Datos que se escriben en la pantalla 01 y se usan en la 02.
class LoginDraft {
  const LoginDraft({required this.phone, required this.dni});

  static const codeLength = 4;

  /// 9 dígitos, sin espacios ni +51.
  final String phone;
  final String dni;

  static bool isValidPhone(String value) => RegExp(r'^9\d{8}$').hasMatch(value);
  static bool isValidDni(String value) => RegExp(r'^\d{8}$').hasMatch(value);

  String get maskedPhone =>
      '+51 ${phone.substring(0, 3)} ··· ${phone.substring(6)}';
}
