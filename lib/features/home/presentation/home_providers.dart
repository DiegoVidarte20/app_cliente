import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../orders/domain/order.dart';
import '../../orders/presentation/orders_providers.dart';
import '../data/mock_home_data.dart';
import '../domain/home_models.dart';

/// Las ofertas ya reservadas dejan de mostrarse; si se cancelan, vuelven.
final homeSummaryProvider = Provider<HomeSummary>((ref) {
  final reserved = {
    for (final o in ref.watch(ordersProvider))
      if (o.stage != OrderStage.cancelled) ?o.fixedPrice?.campaignId,
  };
  return HomeSummary(
    zone: mockHome.zone,
    offers: [
      for (final offer in mockHome.offers)
        if (!reserved.contains(offer.id)) offer,
    ],
  );
});

/// La solicitud que más atención necesita, para destacarla en Inicio.
///
/// Lee [ordersProvider] directo: encadenar providers derivados falla cuando la
/// pantalla estaba en pausa y vuelve (Riverpod los refresca en pleno build).
final featuredOrderProvider = Provider<Order?>((ref) {
  const urgency = [
    OrderStage.finished,
    OrderStage.arrived,
    OrderStage.working,
    OrderStage.onTheWay,
    OrderStage.offers,
    OrderStage.assigned,
    OrderStage.searching,
    OrderStage.disputed,
  ];
  final orders = ref.watch(ordersProvider);
  // El técnico está parado esperando la respuesta.
  final waiting = orders
      .where((o) => o.stage == OrderStage.working && o.pendingExtra != null)
      .firstOrNull;
  if (waiting != null) return waiting;

  for (final stage in urgency) {
    final order = orders.where((o) => o.stage == stage).firstOrNull;
    if (order != null) return order;
  }
  return null;
});
