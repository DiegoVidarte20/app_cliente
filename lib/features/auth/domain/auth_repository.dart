/// Contrato del login. Las pantallas solo conocen esta interfaz.
abstract interface class AuthRepository {
  /// Envía el código por WhatsApp al celular (9 dígitos, sin +51).
  Future<void> requestCode({required String phone, required String dni});

  /// Lanza [AuthException] si el código no es válido.
  Future<void> verifyCode({required String phone, required String code});
}

/// Error con un mensaje listo para mostrar al usuario.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
