import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../../core/utils/format.dart';
import '../../home/domain/home_models.dart';
import '../../home/presentation/notifications_providers.dart';
import '../../profile/domain/address.dart';
import '../../request/domain/request_draft.dart';
import '../../request/domain/service_category.dart';
import '../data/mock_market.dart';
import '../data/mock_orders.dart';
import '../domain/order.dart';
import '../domain/order_exception.dart';
import '../domain/payment.dart';
import '../domain/wallet.dart';

final ordersProvider = NotifierProvider<OrdersNotifier, List<Order>>(
  OrdersNotifier.new,
);

final activeOrdersProvider = Provider<List<Order>>(
  (ref) => ref.watch(ordersProvider).where((o) => o.stage.isActive).toList(),
);

final orderProvider = Provider.family<Order?, String>(
  (ref, id) => ref.watch(ordersProvider).where((o) => o.id == id).firstOrNull,
);

/// Cancelaciones con el técnico ya en camino.
final lateCancellationsProvider = Provider<int>(
  (ref) => ref.watch(ordersProvider).where((o) => o.cancelledLate).length,
);

final walletProvider = NotifierProvider<WalletNotifier, Wallet>(
  WalletNotifier.new,
);

/// Saldo vigente de la billetera, en céntimos.
final walletBalanceProvider = Provider<int>(
  (ref) => ref.watch(walletProvider).balanceAt(DateTime.now()),
);

/// Para probar errores: adelanto, pago, calificación y disputa fallan la primera
/// vez y funcionan al reintentar. Se activa con
/// `flutter run --dart-define=SIMULAR_FALLA=true`.
final simulateFailuresProvider = Provider<bool>(
  (ref) => const bool.fromEnvironment('SIMULAR_FALLA'),
);

class WalletNotifier extends Notifier<Wallet> {
  @override
  Wallet build() => mockWallet();

  void settle(PaymentBreakdown payment) {
    final now = DateTime.now();
    state = state.spend(payment.wallet, now).earn(payment.cashback, now);
  }
}

/// SIMULADO: todo vive en memoria y se pierde al cerrar la app. Aquí se conecta
/// la API real; las pantallas no cambian.
class OrdersNotifier extends Notifier<List<Order>> {
  final _timers = <Timer>{};
  final _failed = <String>{};

  @override
  List<Order> build() {
    ref.onDispose(() {
      for (final timer in _timers) {
        timer.cancel();
      }
      _timers.clear();
    });
    return mockOrders();
  }

  /// Espera simulada del servidor.
  Future<void> _request(String operation) async {
    final fails =
        ref.read(simulateFailuresProvider) && _failed.add(operation);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (fails) {
      throw const OrderException(
        'No se pudo conectar. Revisa tu internet e inténtalo de nuevo.',
      );
    }
  }

  /// La solicitud como está ahora, no como la tenía la pantalla.
  Order _current(String id, OrderStage stage) {
    final order = state.where((o) => o.id == id).firstOrNull;
    if (order == null || order.stage != stage) {
      throw const OrderException(
        'Esta solicitud cambió. Vuelve a abrirla para ver cómo está.',
      );
    }
    return order;
  }

  /// Respuesta simulada de un técnico, si la solicitud sigue en [stage].
  void _later(
    Duration delay,
    String id,
    OrderStage stage,
    void Function(Order order) react,
  ) {
    late final Timer timer;
    timer = Timer(delay, () {
      _timers.remove(timer);
      final order = state.where((o) => o.id == id).firstOrNull;
      if (order != null && order.stage == stage) react(order);
    });
    _timers.add(timer);
  }

  void _notify(
    String orderId,
    String title,
    String body, {
    String? technicianId,
  }) {
    final now = DateTime.now();
    ref
        .read(notificationsProvider.notifier)
        .add(
          AppNotification(
            id: '${now.microsecondsSinceEpoch}',
            title: title,
            body: body,
            createdAt: now,
            orderId: orderId,
            technicianId: technicianId,
            unread: true,
          ),
        );
  }

  void _edit(String id, Order Function(Order) change) =>
      state = [for (final o in state) o.id == id ? change(o) : o];

  /// Publica la solicitud y devuelve su id. Las ofertas van llegando después.
  String add(RequestDraft draft) {
    final now = DateTime.now();
    final id = '${now.microsecondsSinceEpoch}';
    state = [
      Order(
        id: id,
        category: draft.category!,
        title: draft.title,
        createdAt: now,
        address: draft.address!,
        detail: draft.detail,
        photos: draft.photos,
        slot: draft.scheduled ? draft.slot : null,
      ),
      ...state,
    ];
    _simulateMarket(id, draft.category!);
    return id;
  }

  /// El primer técnico pregunta y luego oferta cada uno.
  void _simulateMarket(String id, ServiceCategory category) {
    final technicians = MockMarket.techniciansOf(category);
    if (technicians.isEmpty) return;

    _later(MockMarket.firstQuestion, id, OrderStage.offers, (order) {
      final technician = technicians.first;
      final question = MockMarket.questionOf(category);
      _edit(
        id,
        (o) => o.copyWith(
          askers: [technician],
          questions: {
            technician.id: [ChatMessage(question, DateTime.now())],
          },
        ),
      );
      _notify(
        id,
        '${technician.firstName} tiene una pregunta',
        question,
        technicianId: technician.id,
      );
    });
    for (var i = 0; i < technicians.length; i++) {
      _later(
        MockMarket.bidDelay(i),
        id,
        OrderStage.offers,
        (order) => _receive(order, MockMarket.bid(order, i)),
      );
    }
  }

  void _receive(Order order, Offer offer) {
    if (order.offerOf(offer.technician.id) != null) return;
    _edit(order.id, (o) => o.copyWith(offers: _ranked([...o.offers, offer])));
    _notify(
      order.id,
      'Nueva oferta',
      '${offer.technician.name} ofertó ${formatMoney(offer.price)}.',
    );
  }

  /// La de mejor precio va primero y se recomienda.
  static List<Offer> _ranked(List<Offer> offers) {
    final sorted = [...offers]..sort((a, b) => a.price.compareTo(b.price));
    return [
      for (final (i, offer) in sorted.indexed)
        offer.copyWith(recommended: i == 0),
    ];
  }

  /// Reserva a precio fijo: la toma el primer técnico disponible. Devuelve su
  /// id.
  String reserve({
    required ServiceCategory category,
    required String title,
    required FixedPrice fixedPrice,
    required VisitSlot slot,
    required Address address,
  }) {
    final now = DateTime.now();
    final id = '${now.microsecondsSinceEpoch}';
    state = [
      Order(
        id: id,
        category: category,
        title: title,
        createdAt: now,
        address: address,
        slot: slot,
        stage: OrderStage.searching,
        fixedPrice: fixedPrice,
      ),
      ...state,
    ];
    _later(MockMarket.accept, id, OrderStage.searching, (order) {
      final technician = MockMarket.techniciansOf(category).first;
      _assign(
        id,
        Offer(
          technician: technician,
          price: fixedPrice.price,
          fixedLabor: fixedPrice.labor,
          arrivalMinutes: 25,
          worksLink: '',
        ),
      );
      _notify(
        id,
        'Reservado',
        '${technician.name} tomó tu servicio para el ${slot.label}.',
      );
    });
    return id;
  }

  void answer(String id, String technicianId, String text) {
    _edit(
      id,
      (o) => o.copyWith(questions: _withAnswer(o, [technicianId], text)),
    );
    _bidAfterAnswer(id, technicianId);
  }

  /// Con la respuesta, quien preguntó ya puede ofertar.
  void _bidAfterAnswer(String id, String technicianId) =>
      _later(MockMarket.afterAnswer, id, OrderStage.offers, (order) {
        final technician = order.technicianOf(technicianId);
        if (technician == null) return;
        _receive(order, MockMarket.bidAfterAnswer(order, technician));
      });

  Map<String, List<ChatMessage>> _withAnswer(
    Order order,
    List<String> technicianIds,
    String text,
  ) => {
    for (final MapEntry(:key, :value) in order.questions.entries)
      key: technicianIds.contains(key)
          ? [...value, ChatMessage(text, DateTime.now(), mine: true)]
          : value,
  };

  /// La aclaración responde de una vez a todos los que preguntaron. Las ofertas
  /// quedan marcadas hasta que cada técnico revise el cambio.
  void updateRequest(
    String id, {
    required String detail,
    required String clarification,
    required List<RequestPhoto> photos,
    required VisitSlot? slot,
  }) {
    final before = state.firstWhere((o) => o.id == id);
    final version = before.version + 1;
    _edit(
      id,
      (o) => o.copyWith(
        version: version,
        detail: detail,
        photos: photos,
        slot: () => slot,
        offers: [for (final x in o.offers) x.copyWith(outdated: true)],
        questions: clarification.isEmpty
            ? null
            : _withAnswer(o, o.pendingQuestions, clarification),
      ),
    );

    for (final (i, offer) in before.offers.indexed) {
      _later(
        MockMarket.reviewDelay(i),
        id,
        OrderStage.offers,
        (order) => _review(order, offer.technician.id, i, version),
      );
    }
    if (clarification.isEmpty) return;
    for (final technicianId in before.pendingQuestions) {
      _bidAfterAnswer(id, technicianId);
    }
  }

  void _review(Order order, String technicianId, int i, int version) {
    // Hubo otro cambio después: lo revisará con ese.
    if (order.version != version) return;
    final offers = [
      for (final x in order.offers)
        x.technician.id == technicianId ? MockMarket.review(x, i, version) : x,
    ];
    _edit(order.id, (o) => o.copyWith(offers: _ranked(offers)));
    _notify(
      order.id,
      'Oferta confirmada',
      '${order.technicianOf(technicianId)!.name} revisó tu actualización.',
    );
  }

  /// Elegir técnico cobra el adelanto, si le toca. [shown] es la oferta que vio
  /// el cliente: si ya no es la misma, no se elige ni se cobra.
  Future<void> choose(String id, Offer shown) async {
    var offer = _confirmed(id, shown);
    if (offer.advance > 0) {
      await _request('adelanto');
      // Pudo cambiar mientras se esperaba.
      offer = _confirmed(id, shown);
    }
    _edit(id, (o) => o.copyWith(advance: offer.advance));
    _assign(id, offer);
  }

  Offer _confirmed(String id, Offer shown) {
    final name = shown.technician.firstName;
    final offer = _current(
      id,
      OrderStage.offers,
    ).offerOf(shown.technician.id);
    if (offer == null) throw OrderException('$name retiró su oferta.');
    if (offer.outdated) {
      throw OrderException('$name todavía está revisando tu cambio.');
    }
    if (offer.price != shown.price) {
      throw OrderException(
        '$name cambió su precio a ${formatMoney(offer.price)}. Revísalo antes '
        'de elegir.',
      );
    }
    return offer;
  }

  /// Si es para ahora, el técnico sale de una vez; si no, espera al día.
  void _assign(String id, Offer offer) => _edit(id, (o) {
    final now = DateTime.now();
    final assigned = o.copyWith(
      stage: OrderStage.assigned,
      chosen: offer,
      arrivalCode: mockArrivalCode,
      stageTimes: {OrderStage.assigned: now},
    );
    return o.slot == null ? _depart(assigned, now) : assigned;
  });

  Order _depart(Order order, DateTime now) => order.copyWith(
    stage: OrderStage.onTheWay,
    stageTimes: {...order.stageTimes, OrderStage.onTheWay: now},
    chat: [
      ...order.chat,
      ChatMessage('Hola, ya salgo para allá. ¿Hay estacionamiento cerca?', now),
    ],
  );

  void sendMessage(String id, String text) => _edit(
    id,
    (o) => o.copyWith(
      chat: [...o.chat, ChatMessage(text, DateTime.now(), mine: true)],
    ),
  );

  /// Avanza el servicio un paso. Lo hará el técnico desde Chamba Pro.
  void simulateNextStage(String id) {
    _edit(id, (o) {
      final now = DateTime.now();
      if (o.stage == OrderStage.assigned) return _depart(o, now);
      final next = switch (o.stage) {
        OrderStage.onTheWay => OrderStage.arrived,
        OrderStage.arrived => OrderStage.working,
        OrderStage.working => OrderStage.finished,
        final stage => stage,
      };
      return o.copyWith(stage: next, stageTimes: {...o.stageTimes, next: now});
    });

    final order = state.firstWhere((o) => o.id == id);
    final name = order.chosen!.technician.name;
    switch (order.stage) {
      case OrderStage.arrived:
        _notify(
          id,
          'Llegó tu técnico',
          '$name está en tu puerta. Código ${order.arrivalCode}.',
        );
      case OrderStage.finished:
        _notify(
          id,
          '¿Todo conforme?',
          '$name terminó. Revisa las fotos, confirma y paga en la app.',
        );
      default:
    }
  }

  /// El técnico encontró algo más. Lo pedirá desde Chamba Pro.
  void simulateExtra(String id) {
    _edit(id, (o) => o.copyWith(extras: [...o.extras, MockMarket.extraOf(o)]));
    final order = state.firstWhere((o) => o.id == id);
    _notify(
      id,
      'Ampliación de presupuesto',
      '${order.chosen!.technician.name} detectó: '
          '${order.pendingExtra!.concept}. Apruébala o recházala.',
    );
  }

  void decideExtra(String id, {required bool approve}) => _edit(
    id,
    (o) => o.copyWith(
      extras: [
        for (final e in o.extras)
          e.status == ExtraStatus.pending
              ? e.withStatus(
                  approve ? ExtraStatus.approved : ExtraStatus.rejected,
                )
              : e,
      ],
    ),
  );

  /// No cobra nada: solo cierra la solicitud y mueve la billetera.
  Future<void> pay(
    String id,
    PaymentMethod method,
    PaymentBreakdown payment,
  ) async {
    _current(id, OrderStage.finished);
    await _request('pago');
    _current(id, OrderStage.finished);
    _edit(
      id,
      (o) => o.copyWith(
        stage: OrderStage.closed,
        paid: payment.paid,
        paymentLabel: method.label,
        closedAt: ref.read(clockProvider)(),
      ),
    );
    ref.read(walletProvider.notifier).settle(payment);
  }

  Future<void> rate(
    String id, {
    required int stars,
    required Set<String> tags,
    required String comment,
    required bool sharePhotos,
  }) async {
    _current(id, OrderStage.closed);
    await _request('calificación');
    _edit(id, (o) => o.copyWith(stars: stars));
  }

  Future<void> dispute(
    String id, {
    required String reason,
    required String detail,
    required List<RequestPhoto> photos,
  }) async {
    _current(id, OrderStage.finished);
    await _request('disputa');
    _current(id, OrderStage.finished);
    _edit(id, (o) => o.copyWith(stage: OrderStage.disputed));
  }

  void cancel(String id) => _edit(
    id,
    (o) => o.copyWith(
      stage: OrderStage.cancelled,
      closedAt: ref.read(clockProvider)(),
    ),
  );
}
