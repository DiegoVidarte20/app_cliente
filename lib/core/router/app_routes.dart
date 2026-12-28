/// Rutas de la app en un solo lugar, para no repetir strings.
abstract final class AppRoutes {
  static const login = '/login';
  static const loginCode = '/login/codigo';

  static const home = '/';
  static const notifications = '/notificaciones';
  static String assistant(String id) => '/asistente/$id';

  static const requests = '/solicitudes';
  static String offers(String id) => '/solicitudes/$id/ofertas';
  static String service(String id) => '/solicitudes/$id/servicio';
  static String chat(String id) => '/solicitudes/$id/chat';

  // Estas van sin barra inferior.
  static String updateRequest(String id) => '/solicitud/$id/actualizar';
  static String questions(String id, {String? technician}) => Uri(
    path: '/solicitud/$id/preguntas',
    queryParameters: technician == null ? null : {'tecnico': technician},
  ).toString();
  static String technician(String id, String technicianId) =>
      '/solicitud/$id/tecnico/$technicianId';
  static String payment(String id) => '/solicitud/$id/pago';

  /// [cashback] solo al venir del pago; sin él se califica después.
  static String rating(String id, {int? cashback}) => Uri(
    path: '/solicitud/$id/calificar',
    queryParameters: cashback == null ? null : {'ganado': '$cashback'},
  ).toString();
  static String dispute(String id) => '/solicitud/$id/disputa';

  static const history = '/historial';
  static const profile = '/perfil';

  // Sin barra inferior.
  static const editProfile = '/editar-perfil';
  static const paymentMethods = '/metodos-de-pago';
  static const addCard = '/agregar-tarjeta';

  static const newRequestPath = '/nueva-solicitud';

  /// [category] salta la pregunta 1; [schedule] deja marcado "Programar".
  static String newRequest({String? category, bool schedule = false}) => Uri(
    path: newRequestPath,
    queryParameters: {'categoria': ?category, if (schedule) 'programar': '1'},
  ).toString();
}
