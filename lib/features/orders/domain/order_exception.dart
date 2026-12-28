/// Error con un mensaje listo para mostrar al usuario.
class OrderException implements Exception {
  const OrderException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Lo que se le dice al usuario cuando algo falla, sea del servidor o no.
String orderErrorText(Exception e) =>
    e is OrderException ? e.message : 'Algo salió mal. Inténtalo de nuevo.';
