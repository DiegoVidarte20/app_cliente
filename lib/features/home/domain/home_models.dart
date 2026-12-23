import '../../../core/widgets/assistant_avatar.dart';
import '../../request/domain/service_category.dart';

class HomeSummary {
  const HomeSummary({required this.zone, required this.offers});

  final String zone;

  /// La primera es la destacada en Inicio.
  final List<AssistantOffer> offers;

  AssistantOffer? offerOf(Assistant assistant) =>
      offers.where((o) => o.assistant == assistant).firstOrNull;
}

class AssistantOffer {
  const AssistantOffer({
    required this.id,
    required this.category,
    required this.assistant,
    required this.topic,
    required this.message,
    required this.title,
    required this.shortTitle,
    required this.detail,
    required this.shortDetail,
    required this.price,
    required this.labor,
    required this.ago,
    this.repeatLabel,
  });

  final String id;
  final ServiceCategory category;
  final Assistant assistant;
  final String topic;

  /// Mensaje del chat, sin el saludo. Lo que va entre asteriscos sale en
  /// negrita.
  final String message;
  final String title;
  final String shortTitle;
  final String detail;
  final String shortDetail;

  /// Lo que paga el cliente, en céntimos.
  final int price;

  /// Lo que recibe el técnico, en céntimos.
  final int labor;
  final String ago;

  /// Respuesta rápida "Pedir otra…", que abre una solicitud de [category].
  final String? repeatLabel;
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.assistant,
    this.orderId,
    this.technicianId,
    this.unread = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;

  /// Abre su oferta. Sin asistente es un aviso de la propia app.
  final Assistant? assistant;

  /// Solicitud que abre.
  final String? orderId;

  /// Técnico que preguntó: abre su conversación.
  final String? technicianId;
  final bool unread;

  bool get isToday {
    final now = DateTime.now();
    return createdAt.year == now.year &&
        createdAt.month == now.month &&
        createdAt.day == now.day;
  }

  AppNotification asRead() => AppNotification(
    id: id,
    title: title,
    body: body,
    createdAt: createdAt,
    assistant: assistant,
    orderId: orderId,
    technicianId: technicianId,
  );
}
