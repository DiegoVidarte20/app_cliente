import 'package:app_cliente/features/orders/data/mock_orders.dart';
import 'package:app_cliente/features/orders/domain/order.dart';
import 'package:app_cliente/features/orders/domain/payment.dart';
import 'package:app_cliente/features/orders/domain/technician.dart';
import 'package:app_cliente/features/orders/domain/wallet.dart';
import 'package:app_cliente/features/orders/presentation/offers_screen.dart';
import 'package:app_cliente/features/orders/presentation/orders_screen.dart';
import 'package:app_cliente/features/orders/presentation/payment_screen.dart';
import 'package:app_cliente/features/orders/presentation/service_screen.dart';
import 'package:app_cliente/features/profile/data/mock_profile.dart';
import 'package:app_cliente/features/request/domain/service_category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

const _simulate = 'Simular siguiente paso ›';

Future<void> _openOrders(WidgetTester tester) async {
  await startApp(tester);
  await login(tester);
  await tapText(tester, 'Solicitudes');
}

Future<void> _untilPayment(WidgetTester tester) async {
  await tapText(tester, 'Ver 3 ofertas');
  await tapText(tester, 'Elegir a Marco');
  for (var i = 0; i < 3; i++) {
    await tapText(tester, _simulate);
  }
  expect(find.byType(PaymentScreen), findsOneWidget);
}

void main() {
  testWidgets('De las ofertas al pago y la calificación', (tester) async {
    await _openOrders(tester);
    await tapText(tester, 'Ver 3 ofertas');
    await tapText(tester, 'Elegir a Marco');
    expect(find.byType(ServiceScreen), findsOneWidget);
    expect(find.text('48 21'), findsOneWidget);

    await tapText(tester, _simulate);
    await tapText(tester, _simulate);
    expect(find.text('48 21'), findsNothing);
    expect(find.text('Cancelar'), findsNothing);
    await tapText(tester, _simulate);

    expect(find.text('S/ 90.00'), findsOneWidget);
    expect(find.text('S/ 15.93'), findsOneWidget);
    expect(find.text('S/ 93.43'), findsOneWidget);
    await tapText(tester, 'Tarjeta');
    await tapText(tester, 'Pagar S/ 93.43 con Visa');

    expect(find.textContaining('ganaste S/ 2.70'), findsOneWidget);
    expect(isEnabled(tester, 'Enviar calificación'), isFalse);
    await tester.tap(find.byTooltip('5 estrellas'));
    await tester.pump();
    await tapText(tester, 'Enviar calificación');

    expect(find.byType(OrdersScreen), findsOneWidget);
    expect(find.text('0 en curso'), findsOneWidget);
    expect(find.text('Pagaste S/ 93.43 · boleta enviada'), findsOneWidget);
    await tapText(tester, 'Inicio');
    expect(find.text('S/ 2.70'), findsOneWidget);
  });

  testWidgets('Responder una pregunta quita el aviso', (tester) async {
    await _openOrders(tester);
    await tapText(tester, 'Responder');
    expect(find.text('Marco · 1'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Es constante, PVC.');
    await tapText(tester, 'Enviar');
    expect(find.text('Es constante, PVC.'), findsOneWidget);
    expect(find.text('Marco · 1'), findsNothing);

    await tapText(tester, 'Ver ofertas');
    expect(find.byType(OffersScreen), findsOneWidget);
    expect(find.text('Preguntas'), findsOneWidget);
  });

  testWidgets('Actualizar sube la versión y responde las preguntas', (
    tester,
  ) async {
    await _openOrders(tester);
    await tapText(tester, 'Ver 3 ofertas');
    expect(find.text('TU SOLICITUD · V1'), findsOneWidget);
    await tapText(tester, 'Actualizar');
    expect(isEnabled(tester, 'Publicar actualización'), isFalse);
    await tester.enterText(find.byType(TextField).first, 'Tubería de PVC.');
    await tester.pump();
    await tapText(tester, 'Publicar actualización');
    expect(find.text('TU SOLICITUD · V2'), findsOneWidget);
    expect(find.text('Preguntas'), findsOneWidget);
  });

  testWidgets('Ordenar por llegada pone a Jorge antes que a Daniel', (
    tester,
  ) async {
    await _openOrders(tester);
    await tapText(tester, 'Ver 3 ofertas');
    double y(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(y('Daniel Rojas'), lessThan(y('Jorge Luna')));
    await tapText(tester, 'Llega antes');
    expect(y('Jorge Luna'), lessThan(y('Daniel Rojas')));
  });

  testWidgets('Elegir desde el perfil del técnico', (tester) async {
    await _openOrders(tester);
    await tapText(tester, 'Ver 3 ofertas');
    await tapText(tester, 'Ver 6 trabajos · 2 en tu edificio ›');
    expect(find.text('Cambio de llave de paso'), findsOneWidget);
    await tapText(tester, 'Electricidad');
    expect(find.text('Cambio de llave de paso'), findsNothing);
    await tapText(tester, 'Elegir a Jorge por S/ 129.47');
    expect(find.text('Jorge llega en 30 min'), findsOneWidget);
  });

  testWidgets('El chat guarda los mensajes', (tester) async {
    await _openOrders(tester);
    await tapText(tester, 'Ver 3 ofertas');
    await tapText(tester, 'Elegir a Marco');
    await tester.tap(find.byTooltip('Escribir a Marco'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Estoy en casa');
    expect(find.text('Estoy en casa'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.byType(ServiceScreen), findsOneWidget);
  });

  testWidgets('Cancelar pide confirmar', (tester) async {
    await _openOrders(tester);
    await tapText(tester, 'Ver 3 ofertas');
    await tapText(tester, 'Cancelar solicitud');
    await tapText(tester, 'Volver');
    expect(find.byType(OffersScreen), findsOneWidget);
    await tapText(tester, 'Cancelar solicitud');
    await tapText(tester, 'Sí, cancelar');
    expect(find.text('CANCELADA'), findsOneWidget);
  });

  testWidgets('Abrir disputa pide motivo y detalle', (tester) async {
    await _openOrders(tester);
    await _untilPayment(tester);
    await tapText(tester, 'Algo no está bien, abrir disputa');
    await tapText(tester, 'Trabajo incompleto');
    expect(isEnabled(tester, 'Enviar disputa'), isFalse);
    await tester.enterText(find.byType(TextField), 'Sigue goteando.');
    await tester.pump();
    await tapText(tester, 'Enviar disputa');
    expect(find.text('EN DISPUTA'), findsOneWidget);
  });

  testWidgets('No se desborda en pantalla chica con letra grande', (
    tester,
  ) async {
    await startApp(tester, size: const Size(320, 568), textScale: 1.3);
    await login(tester);
    await tapText(tester, 'Solicitudes');
    await tapText(tester, 'Responder');
    await tapText(tester, 'Ver ofertas');
    await tapText(tester, 'Actualizar');
    await tapText(tester, 'Descartar');
    await tapText(tester, 'Ver 6 trabajos · 2 en tu edificio ›');
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Elegir a Marco');
    for (var i = 0; i < 3; i++) {
      await tapText(tester, _simulate);
    }
    await tapText(tester, 'Algo no está bien, abrir disputa');
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Ya pagué S/ 93.43');
    expect(find.text('¡Pago recibido!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Al cerrarse se puede elegir entre las que llegaron', (
    tester,
  ) async {
    Order order(List<Offer> offers) => Order(
      id: 'x',
      category: ServiceCategory.gasfiteria,
      title: 'Fuga de agua · Baño',
      createdAt: DateTime.now().subtract(Order.offersWindow),
      address: mockProfile.mainAddress,
      offers: offers,
    );
    Future<void> open(Order order) => tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        child: MaterialApp(home: OffersScreen(order: order)),
      ),
    );
    await open(order(mockOrders().first.offers));
    expect(find.text('CERRADA'), findsOneWidget);
    expect(isEnabled(tester, 'Elegir a Marco'), isTrue);
    await open(order(const []));
    expect(find.textContaining('No llegaron ofertas'), findsOneWidget);
  });

  testWidgets('Las ofertas muestran la cuenta regresiva', (tester) async {
    await _openOrders(tester);
    await tapText(tester, 'Ver 3 ofertas');
    // La solicitud de ejemplo se publicó hace 4 minutos.
    expect(find.textContaining(RegExp(r'ABIERTAS · 1[01]:\d\d')), findsOne);
  });

  // Montos de `quote()` del simulador: mano de obra → total.
  test('La tarifa depende del nivel del técnico', () {
    void check(TechnicianLevel level, int price, int labor) {
      final p = PaymentBreakdown(price: price, level: level);
      expect(p.labor, labor);
      expect(p.fee, price - labor);
    }

    check(TechnicianLevel.pro, 10593, 9000);
    check(TechnicianLevel.pro, 12947, 11000);
    check(TechnicianLevel.pro, 9181, 7800);
    check(TechnicianLevel.pro, 14124, 12000);
    check(TechnicianLevel.base, 12607, 10200);
    check(TechnicianLevel.elite, 11180, 10000);
  });

  test('La billetera solo descuenta la tarifa', () {
    PaymentBreakdown pay(int balance) => PaymentBreakdown(
      price: 10593,
      level: TechnicianLevel.pro,
      walletBalance: balance,
    );
    expect(pay(1250).total, 9343);
    expect(pay(50000).wallet, 1593);
    expect(pay(50000).total, 9000);
  });

  test('Topes del cashback y de la pensión', () {
    PaymentBreakdown pay(int price) =>
        PaymentBreakdown(price: price, level: TechnicianLevel.pro);
    expect(pay(10593).cashback, 270);
    expect(pay(200000).cashback, 3000);
    expect(pay(9181).pension, 92);
    // La boleta del técnico pasa de S/ 700: solo suma la de CHAMBA.
    expect(pay(117700).pension, 177);
  });

  test('La billetera vence a los 60 días y gasta lo que vence antes', () {
    final start = DateTime(2026, 12, 1);
    DateTime day(int n) => start.add(Duration(days: n));
    final wallet = const Wallet([]).earn(500, start).earn(300, day(30));
    expect(wallet.balanceAt(day(59)), 800);
    expect(wallet.balanceAt(day(60)), 300);

    final spent = wallet.spend(600, day(31));
    expect(spent.balanceAt(day(31)), 200);
    expect(spent.creditsAt(day(31)).single.expiresAt, day(90));
  });
}
