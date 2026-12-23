import '../../request/domain/service_category.dart';
import '../domain/order.dart';
import '../domain/payment.dart';
import '../domain/technician.dart';
import 'mock_technicians.dart';

/// SIMULADO: cómo responden los técnicos a una solicitud nueva. Los tiempos,
/// precios y textos son los del simulador de CHAMBA. Con la API real se borra.
abstract final class MockMarket {
  static const firstQuestion = Duration(milliseconds: 1500);
  static const afterAnswer = Duration(milliseconds: 2500);
  static const accept = Duration(milliseconds: 2500);

  static Duration bidDelay(int i) => Duration(milliseconds: 4500 + 3000 * i);

  static List<Technician> techniciansOf(ServiceCategory category) =>
      switch (category) {
        ServiceCategory.gasfiteria => const [mockMarco, mockDaniel, mockJorge],
        ServiceCategory.electricidad => const [mockLuis, mockJorge],
        ServiceCategory.cerrajeria => const [mockLuis],
        ServiceCategory.limpieza => const [mockRosa],
        ServiceCategory.aire => const [mockDaniel],
        ServiceCategory.pintura => const [mockPablo],
      };

  static String questionOf(ServiceCategory category) => switch (category) {
    ServiceCategory.gasfiteria =>
      '¿La fuga es constante o solo al abrir la llave? '
          '¿De qué material es la tubería?',
    ServiceCategory.electricidad =>
      '¿Salta la llave del tablero o solo no hay luz en ese punto?',
    ServiceCategory.cerrajeria =>
      '¿La puerta es de madera o metal y la chapa es de sobreponer o embutir?',
    ServiceCategory.limpieza =>
      '¿Cuántos ambientes y baños tiene? ¿Hay mascotas?',
    ServiceCategory.pintura =>
      '¿Las paredes tienen humedad o grietas? ¿Altura del techo?',
    ServiceCategory.aire =>
      '¿Marca y capacidad del equipo? ¿Cuándo fue el último mantenimiento?',
  };

  static Offer bid(Order order, int i) => _offer(
    order,
    techniciansOf(order.category)[i],
    // El pintor cobra completo: así hay un caso con adelanto.
    laborRate: order.category == ServiceCategory.pintura ? 1 : 0.9 + 0.12 * i,
    minutes: const [25, 50, 40][i],
    quote: switch (i) {
      0 when order.category == ServiceCategory.pintura =>
        '"Nuevo en la app, con ganas de ganar mis primeras estrellas."',
      0 when order.photos.isNotEmpty =>
        '"Por la foto lo resuelvo en la visita."',
      1 when order.slot == null => '"Puedo pasar hoy mismo."',
      _ => null,
    },
  );

  /// Oferta de quien preguntó, cuando ya le respondieron.
  static Offer bidAfterAnswer(Order order, Technician technician) => _offer(
    order,
    technician,
    laborRate: 0.95,
    minutes: 30,
    quote: '"Gracias por responder; con eso ya puedo darte precio cerrado."',
  );

  static Duration reviewDelay(int i) => Duration(milliseconds: 2500 + 1500 * i);

  /// El técnico revisa el cambio: uno mantiene su precio y el siguiente lo
  /// sube 8 %.
  static Offer review(Offer offer, int i, int version) {
    if (i.isEven) {
      return offer.copyWith(
        quote: '"Vi la actualización; mantengo mi precio."',
        outdated: false,
        confirmedVersion: version,
      );
    }
    final labor = (offer.breakdown().labor * 1.08 / 100).round() * 100;
    return offer.copyWith(
      price: PaymentBreakdown.priceFor(labor, offer.technician.level),
      quote: '"Con la nueva información ajusté mi precio."',
      outdated: false,
      confirmedVersion: version,
    );
  }

  static BudgetExtra extraOf(Order order) => BudgetExtra(
    concept: switch (order.category) {
      ServiceCategory.gasfiteria => 'Cambio de llave de paso interna',
      _ => 'Material adicional',
    },
    labor: 5000,
    price: PaymentBreakdown.priceFor(5000, order.chosen!.technician.level),
  );

  static Offer _offer(
    Order order,
    Technician technician, {
    required double laborRate,
    required int minutes,
    String? quote,
  }) {
    final soles = switch (order.category) {
      ServiceCategory.gasfiteria => 100,
      ServiceCategory.electricidad => 110,
      ServiceCategory.cerrajeria => 120,
      ServiceCategory.limpieza => 80,
      ServiceCategory.pintura => 260,
      ServiceCategory.aire => 130,
    };
    final labor = (soles * laborRate).round() * 100;
    return Offer(
      technician: technician,
      price: PaymentBreakdown.priceFor(labor, technician.level),
      arrivalMinutes: minutes,
      worksLink: switch (technician.id) {
        'jorge' => 'Ver 6 trabajos · 2 en tu edificio',
        'daniel' => 'Ver 1 trabajo',
        'pablo' => 'Ver perfil',
        _ => 'Ver 3 trabajos',
      },
      quote: quote,
      note: switch (technician.metrics.firstOrNull) {
        final m? => '${m.label.toLowerCase()} ${m.value}',
        null => null,
      },
    );
  }
}
