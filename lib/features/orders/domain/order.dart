import '../../profile/domain/address.dart';
import '../../request/domain/request_draft.dart';
import '../../request/domain/service_category.dart';
import 'payment.dart';
import 'technician.dart';

enum OrderStage {
  /// Publicada: recibe ofertas y preguntas.
  offers,

  /// Reservada a precio fijo: falta que un técnico la tome.
  searching,

  /// Con técnico, para el día programado.
  assigned,
  onTheWay,
  arrived,
  working,

  /// El técnico terminó: falta pagar.
  finished,
  disputed,
  closed,
  cancelled;

  bool get isActive => this != closed && this != cancelled;
}

class Offer {
  const Offer({
    required this.technician,
    required this.price,
    required this.arrivalMinutes,
    required this.worksLink,
    this.quote,
    this.note,
    this.recommended = false,
    this.fixedLabor,
    this.outdated = false,
    this.confirmedVersion,
  });

  final Technician technician;

  /// Total en céntimos.
  final int price;
  final int arrivalMinutes;
  final String worksLink;
  final String? quote;
  final String? note;
  final bool recommended;

  /// Mano de obra pactada, solo en las ofertas a precio fijo.
  final int? fixedLabor;

  /// Hecha antes de que el cliente cambiara la solicitud.
  final bool outdated;

  /// Versión de la solicitud que el técnico ya revisó.
  final int? confirmedVersion;

  int get advance => PaymentBreakdown.advanceFor(price);

  Offer copyWith({
    int? price,
    String? quote,
    bool? recommended,
    bool? outdated,
    int? confirmedVersion,
  }) => Offer(
    technician: technician,
    price: price ?? this.price,
    arrivalMinutes: arrivalMinutes,
    worksLink: worksLink,
    quote: quote ?? this.quote,
    note: note,
    recommended: recommended ?? this.recommended,
    fixedLabor: fixedLabor,
    outdated: outdated ?? this.outdated,
    confirmedVersion: confirmedVersion ?? this.confirmedVersion,
  );

  PaymentBreakdown breakdown({int walletBalance = 0}) => PaymentBreakdown(
    price: price,
    level: technician.level,
    walletBalance: walletBalance,
    fixedLabor: fixedLabor,
  );
}

/// Oferta de un asistente: precio cerrado, en céntimos.
typedef FixedPrice = ({String campaignId, int price, int labor});

enum ExtraStatus { pending, approved, rejected }

/// Ampliación de presupuesto que pide el técnico durante el trabajo.
class BudgetExtra {
  const BudgetExtra({
    required this.concept,
    required this.labor,
    required this.price,
    this.status = ExtraStatus.pending,
  });

  /// Lo que encontró el técnico.
  final String concept;

  /// Lo que recibe el técnico, en céntimos.
  final int labor;

  /// Lo que paga el cliente, en céntimos.
  final int price;
  final ExtraStatus status;

  BudgetExtra withStatus(ExtraStatus status) =>
      BudgetExtra(concept: concept, labor: labor, price: price, status: status);
}

class ChatMessage {
  const ChatMessage(this.text, this.time, {this.mine = false});

  final String text;
  final DateTime time;
  final bool mine;
}

class Order {
  const Order({
    required this.id,
    required this.category,
    required this.title,
    required this.createdAt,
    required this.address,
    this.detail = '',
    this.photos = const [],
    this.slot,
    this.version = 1,
    this.views = 0,
    this.offers = const [],
    this.questions = const {},
    this.askers = const [],
    this.fixedPrice,
    this.stage = OrderStage.offers,
    this.chosen,
    this.stageTimes = const {},
    this.chat = const [],
    this.arrivalCode,
    this.extras = const [],
    this.advance = 0,
    this.paid,
    this.paymentLabel,
    this.stars,
    this.closedAt,
  });

  /// Cuánto tiempo recibe ofertas desde que se publica.
  static const offersWindow = Duration(minutes: 15);

  final String id;
  final ServiceCategory category;
  final String title;
  final DateTime createdAt;

  /// Dónde es el servicio. Al técnico se le muestra recién al elegirlo.
  final Address address;
  final String detail;
  final List<RequestPhoto> photos;

  /// Null: lo antes posible.
  final VisitSlot? slot;
  final int version;
  final int views;
  final List<Offer> offers;

  /// Conversación previa con cada técnico, por id.
  final Map<String, List<ChatMessage>> questions;

  /// Técnicos que preguntaron, hayan ofertado o no.
  final List<Technician> askers;
  final FixedPrice? fixedPrice;
  final OrderStage stage;
  final Offer? chosen;

  /// Cuándo se llegó a cada etapa.
  final Map<OrderStage, DateTime> stageTimes;
  final List<ChatMessage> chat;
  final String? arrivalCode;
  final List<BudgetExtra> extras;

  /// Pagado al elegir técnico, en céntimos.
  final int advance;
  final int? paid;

  /// "Yape", "Plin" o "Tarjeta".
  final String? paymentLabel;
  final int? stars;
  final DateTime? closedAt;

  BudgetExtra? get pendingExtra =>
      extras.where((e) => e.status == ExtraStatus.pending).firstOrNull;

  List<BudgetExtra> get approvedExtras =>
      extras.where((e) => e.status == ExtraStatus.approved).toList();

  /// Precio del técnico elegido más las ampliaciones aprobadas.
  int get price =>
      approvedExtras.fold(chosen!.price, (sum, e) => sum + e.price);

  PaymentBreakdown breakdown({int walletBalance = 0}) => PaymentBreakdown(
    price: price,
    level: chosen!.technician.level,
    fixedLabor: approvedExtras.fold(
      chosen!.breakdown().labor,
      (sum, e) => sum! + e.labor,
    ),
    walletBalance: walletBalance,
    advance: advance,
  );

  /// Cancelada con el técnico ya en camino.
  bool get cancelledLate =>
      stage == OrderStage.cancelled &&
      stageTimes.containsKey(OrderStage.onTheWay);

  /// Pagada y sin calificar todavía.
  bool get canRate => stage == OrderStage.closed && stars == null;

  DateTime get offersCloseAt => createdAt.add(offersWindow);

  Technician? technicianOf(String id) =>
      offerOf(id)?.technician ?? askers.where((t) => t.id == id).firstOrNull;

  /// "llega en 25 min", o el día si está programada.
  String arrivalOf(Offer offer) =>
      slot?.label ?? 'llega en ${offer.arrivalMinutes} min';

  Offer? offerOf(String technicianId) =>
      offers.where((o) => o.technician.id == technicianId).firstOrNull;

  /// Técnicos cuya última pregunta sigue sin respuesta.
  List<String> get pendingQuestions => [
    for (final MapEntry(:key, :value) in questions.entries)
      if (value.isNotEmpty && !value.last.mine) key,
  ];

  String get whenLabel => slot?.label ?? 'lo antes posible';

  String get photosLabel => switch (photos.length) {
    0 => 'Sin fotos',
    1 => '1 foto',
    final n => '$n fotos',
  };

  Order copyWith({
    String? detail,
    List<RequestPhoto>? photos,
    VisitSlot? Function()? slot,
    int? version,
    List<Offer>? offers,
    Map<String, List<ChatMessage>>? questions,
    List<Technician>? askers,
    OrderStage? stage,
    Offer? chosen,
    Map<OrderStage, DateTime>? stageTimes,
    List<ChatMessage>? chat,
    String? arrivalCode,
    List<BudgetExtra>? extras,
    int? advance,
    int? paid,
    String? paymentLabel,
    int? stars,
    DateTime? closedAt,
  }) => Order(
    id: id,
    category: category,
    title: title,
    createdAt: createdAt,
    address: address,
    detail: detail ?? this.detail,
    photos: photos ?? this.photos,
    slot: slot == null ? this.slot : slot(),
    version: version ?? this.version,
    views: views,
    offers: offers ?? this.offers,
    questions: questions ?? this.questions,
    askers: askers ?? this.askers,
    fixedPrice: fixedPrice,
    stage: stage ?? this.stage,
    chosen: chosen ?? this.chosen,
    stageTimes: stageTimes ?? this.stageTimes,
    chat: chat ?? this.chat,
    arrivalCode: arrivalCode ?? this.arrivalCode,
    extras: extras ?? this.extras,
    advance: advance ?? this.advance,
    paid: paid ?? this.paid,
    paymentLabel: paymentLabel ?? this.paymentLabel,
    stars: stars ?? this.stars,
    closedAt: closedAt ?? this.closedAt,
  );
}
