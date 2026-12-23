import '../../../core/widgets/assistant_avatar.dart';
import '../../request/domain/service_category.dart';
import '../domain/home_models.dart';

/// Datos de ejemplo del Figma. Reemplazar por la API real.
const mockHome = HomeSummary(
  zone: 'Lima Moderna',
  offers: [
    AssistantOffer(
      id: 'rosita-limpieza',
      category: ServiceCategory.limpieza,
      assistant: Assistant.rosita,
      topic: 'limpieza y hogar',
      message:
          'Tengo *1 oferta* de limpieza para esta semana. '
          'Reservas con un toque y pagas al terminar.',
      title: 'Limpieza de departamento hasta 80 m²',
      shortTitle: 'Limpieza de depa · hasta 80 m²',
      detail:
          'Esta semana · precio fijo · el primer técnico verificado '
          'disponible · garantía y boleta',
      shortDetail: 'Esta semana · garantía y boleta',
      price: 9000,
      labor: 7800,
      ago: 'hace 5 min',
      repeatLabel: 'Pedir otra limpieza',
    ),
    // El Figma solo dibuja el chat de Rosita: este sale de la notificación.
    AssistantOffer(
      id: 'juan-terma',
      category: ServiceCategory.electricidad,
      assistant: Assistant.juan,
      topic: 'electricidad',
      message:
          'Tu terma cumple *6 meses* desde la revisión. '
          'Reservas con un toque y pagas al terminar.',
      title: 'Mantenimiento de terma',
      shortTitle: 'Mantenimiento de terma',
      detail:
          'Precio fijo · el primer técnico verificado disponible · '
          'garantía y boleta',
      shortDetail: 'Garantía y boleta',
      price: 6000,
      labor: 5200,
      ago: 'hace 20 min',
    ),
  ],
);

List<AppNotification> mockNotifications() => [
  AppNotification(
    id: 'rosita-limpieza',
    title: 'Rosita · Limpieza',
    body: 'Limpieza de departamento hasta 80 m² por S/ 90, esta semana.',
    createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    assistant: Assistant.rosita,
    unread: true,
  ),
  AppNotification(
    id: 'juan-terma',
    title: 'Juan · Electricidad',
    body:
        'Tu terma cumple 6 meses desde la revisión. '
        'Mantenimiento por S/ 60.',
    createdAt: DateTime.now().subtract(const Duration(minutes: 20)),
    assistant: Assistant.juan,
    unread: true,
  ),
  AppNotification(
    id: 'servicio-confirmado',
    title: 'Servicio confirmado',
    body:
        'Pagaste S/ 91.81 por la limpieza con Rosa Paredes. '
        'Tus boletas llegaron a tu correo.',
    createdAt: DateTime.now().subtract(const Duration(days: 11)),
    orderId: 'limpieza-oct',
  ),
];
