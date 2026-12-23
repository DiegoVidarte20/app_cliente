import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/widgets/app_tag.dart';
import '../domain/order.dart';

/// Cómo se muestra una solicitud según su etapa, y qué pantalla abre.
typedef OrderStatus = ({
  String tag,
  AppTagTone tone,
  String? note,
  String action,
  String route,
});

// Solo la etapa de ofertas está en el Figma; el resto sigue su estilo.
OrderStatus statusOf(Order order) {
  final name = order.chosen?.technician.firstName;
  final count = order.offers.length;
  final offers = count == 1 ? '1 oferta' : '$count ofertas';
  final service = AppRoutes.service(order.id);

  return switch (order.stage) {
    OrderStage.offers when count == 0 => (
      tag: 'ESPERANDO',
      tone: AppTagTone.neutral,
      note: 'Te avisaremos cuando llegue la primera oferta.',
      action: 'Ver solicitud',
      route: AppRoutes.offers(order.id),
    ),
    OrderStage.offers => (
      tag: offers.toUpperCase(),
      tone: AppTagTone.lime,
      note: null,
      action: 'Ver $offers',
      route: AppRoutes.offers(order.id),
    ),
    OrderStage.searching => (
      tag: 'BUSCANDO',
      tone: AppTagTone.neutral,
      note: 'Te avisaremos cuando un técnico tome tu reserva.',
      action: 'Ver reserva',
      route: service,
    ),
    OrderStage.assigned => (
      tag: 'RESERVADO',
      tone: AppTagTone.success,
      note: '$name va el ${order.whenLabel}.',
      action: 'Ver servicio',
      route: service,
    ),
    OrderStage.onTheWay => (
      tag: 'EN CAMINO',
      tone: AppTagTone.success,
      note: '$name llega en ${order.chosen!.arrivalMinutes} min.',
      action: 'Ver servicio',
      route: service,
    ),
    OrderStage.working when order.pendingExtra != null => (
      tag: 'POR APROBAR',
      tone: AppTagTone.warning,
      note: '$name pide ampliar el presupuesto.',
      action: 'Revisar ampliación',
      route: service,
    ),
    OrderStage.arrived || OrderStage.working => (
      tag: 'EN CASA',
      tone: AppTagTone.success,
      note: '$name ya está contigo.',
      action: 'Ver servicio',
      route: service,
    ),
    OrderStage.finished => (
      tag: 'POR PAGAR',
      tone: AppTagTone.warning,
      note: '$name terminó. Revisa el trabajo y paga.',
      action: 'Revisar y pagar',
      route: AppRoutes.payment(order.id),
    ),
    OrderStage.disputed => (
      tag: 'EN DISPUTA',
      tone: AppTagTone.error,
      note: 'Te llamaremos en menos de 2 h. No pagas hasta que se resuelva.',
      action: 'Ver servicio',
      route: service,
    ),
    OrderStage.closed => (
      tag: 'TERMINADO',
      tone: AppTagTone.success,
      note: null,
      action: 'Ver historial',
      route: AppRoutes.history,
    ),
    OrderStage.cancelled => (
      tag: 'CANCELADA',
      tone: AppTagTone.neutral,
      note: null,
      action: 'Ver solicitudes',
      route: AppRoutes.requests,
    ),
  };
}

/// Abre la solicitud desde otra pestaña. El pago va encima, sin barra inferior;
/// lo demás cambia de pestaña.
void openOrder(BuildContext context, Order order) {
  final route = statusOf(order).route;
  order.stage == OrderStage.finished ? context.push(route) : context.go(route);
}
