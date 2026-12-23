import '../domain/auth_repository.dart';

/// SIMULADO: no envía WhatsApp y acepta cualquier código.
/// Reemplazar por la API real antes de publicar.
class FakeAuthRepository implements AuthRepository {
  const FakeAuthRepository();

  static const _delay = Duration(milliseconds: 600);

  @override
  Future<void> requestCode({required String phone, required String dni}) =>
      Future.delayed(_delay);

  @override
  Future<void> verifyCode({required String phone, required String code}) =>
      Future.delayed(_delay);
}
