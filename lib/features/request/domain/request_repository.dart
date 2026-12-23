import 'request_draft.dart';

abstract interface class RequestRepository {
  /// Lanza [RequestException] si no se pudo publicar.
  Future<void> publish(RequestDraft draft);
}

/// Error con un mensaje listo para mostrar al usuario.
class RequestException implements Exception {
  const RequestException(this.message);

  final String message;

  @override
  String toString() => message;
}
