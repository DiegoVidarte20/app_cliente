import 'package:app_cliente/features/history/presentation/history_screen.dart';
import 'package:app_cliente/features/home/presentation/home_screen.dart';
import 'package:app_cliente/features/orders/presentation/offers_screen.dart';
import 'package:app_cliente/features/orders/presentation/orders_screen.dart';
import 'package:app_cliente/features/orders/presentation/payment_screen.dart';
import 'package:app_cliente/features/orders/presentation/questions_screen.dart';
import 'package:app_cliente/features/orders/presentation/service_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

const _simulate = 'Simular siguiente paso ›';

Future<void> _publish(
  WidgetTester tester,
  String category,
  String first,
  String second,
) async {
  await tapText(tester, category);
  await tapText(tester, first);
  await tapText(tester, 'Siguiente');
  await tapText(tester, second);
  await tapText(tester, 'Siguiente');
  await tapText(tester, 'Seguir sin foto');
  await tapText(tester, 'Publicar y recibir ofertas');
  expect(find.byType(OffersScreen), findsOneWidget);
}

Future<void> _wait(WidgetTester tester, int seconds) async {
  await tester.pump(Duration(seconds: seconds));
  await tester.pumpAndSettle();
}

/// Reserva la oferta de Rosita y la deja buscando técnico.
Future<void> _reserve(WidgetTester tester) async {
  await tapText(tester, 'Reservar');
  await tester.ensureVisible(find.text('Reservar').last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Reservar').last);
  // Sin pumpAndSettle: esperaría a que el técnico acepte.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  expect(find.text('Buscando técnico'), findsOneWidget);
}

void main() {
  testWidgets('Una solicitud nueva recibe pregunta y ofertas', (tester) async {
    await startApp(tester);
    await login(tester);
    await _publish(tester, 'Gasfitería', 'Terma', 'Cocina');
    await _wait(tester, 2);
    expect(find.text('Preguntas · 1'), findsOneWidget);
    await _wait(tester, 10);
    expect(find.text('S/ 105.93'), findsOneWidget);
    expect(find.text('S/ 126.07'), findsOneWidget);
    expect(find.text('S/ 134.18'), findsOneWidget);
    expect(find.text('RECOMENDADA'), findsOneWidget);
    await tapText(tester, 'Elegir a Marco');
    expect(find.text('Marco llega en 25 min'), findsOneWidget);
  });

  testWidgets('Responder antes de la oferta trae la suya, sin repetirla', (
    tester,
  ) async {
    await startApp(tester);
    await login(tester);
    await _publish(tester, 'Limpieza', 'Regular', 'Hasta 50 m²');
    await _wait(tester, 2);
    await tapText(tester, 'Preguntas · 1');
    expect(find.text('Rosa · aún no cotiza'), findsOneWidget);
    await tapText(tester, 'No estoy seguro');
    await _wait(tester, 10);
    await tapText(tester, 'Ver ofertas');
    expect(find.text('Rosa Paredes'), findsOneWidget);
  });

  testWidgets('Reservar cobra el precio fijo exacto', (tester) async {
    await startApp(tester);
    await login(tester);
    await _reserve(tester);
    await _wait(tester, 3);
    expect(find.byType(ServiceScreen), findsOneWidget);
    expect(find.textContaining('Rosa va el'), findsOneWidget);

    await tapText(tester, _simulate);
    expect(find.text('Rosa llega en 25 min'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tapText(tester, _simulate);
    }
    expect(find.byType(PaymentScreen), findsOneWidget);
    // 90 = 78 + 12. La tarifa es 12, así que la billetera solo usa eso.
    expect(find.text('S/ 78.00'), findsNWidgets(2));
    expect(find.text('S/ 12.00'), findsOneWidget);
    await tapText(tester, 'Ya pagué S/ 78.00');
    await tapText(tester, 'Ahora no');

    await tapText(tester, 'Inicio');
    expect(find.text('Limpieza de depa · hasta 80 m²'), findsNothing);
  });

  testWidgets('El historial ya abierto se actualiza al pagar', (tester) async {
    await startApp(tester);
    await login(tester);
    await tapText(tester, 'Historial');
    expect(find.text('9 servicios'), findsOneWidget);
    await tapText(tester, 'Solicitudes');
    await tapText(tester, 'Ver 3 ofertas');
    await tapText(tester, 'Elegir a Marco');
    for (var i = 0; i < 3; i++) {
      await tapText(tester, _simulate);
    }
    await tapText(tester, 'Ya pagué S/ 93.43');
    await tapText(tester, 'Ahora no');
    await tapText(tester, 'Historial');
    expect(find.text('10 servicios'), findsOneWidget);
  });

  testWidgets('Cancelar la reserva devuelve la oferta a Inicio', (
    tester,
  ) async {
    await startApp(tester);
    await login(tester);
    await _reserve(tester);
    await tester.tap(find.text('Cancelar reserva'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Sí, cancelar'));
    await _wait(tester, 5);
    expect(find.byType(OrdersScreen), findsOneWidget);
    expect(find.text('CANCELADA'), findsOneWidget);
    await tapText(tester, 'Inicio');
    expect(find.text('Limpieza de depa · hasta 80 m²'), findsOneWidget);
  });

  testWidgets('La tarjeta de Inicio sigue al servicio', (tester) async {
    await startApp(tester);
    await login(tester);
    expect(find.text('Marco te hizo una pregunta.'), findsOneWidget);
    await tapText(tester, 'Fuga de agua · Baño');
    expect(find.byType(OffersScreen), findsOneWidget);
    await tapText(tester, 'Elegir a Marco');
    await tapText(tester, 'Inicio');
    expect(find.text('EN CAMINO'), findsOneWidget);
    await tapText(tester, 'Fuga de agua · Baño');
    for (var i = 0; i < 3; i++) {
      await tapText(tester, _simulate);
    }
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Inicio');
    await tapText(tester, 'Fuga de agua · Baño');
    expect(find.byType(PaymentScreen), findsOneWidget);
  });

  testWidgets('Cada aviso abre su pantalla', (tester) async {
    await startApp(tester);
    await login(tester);
    await _publish(tester, 'Cerrajería', 'Apertura', 'Estoy afuera');
    await _wait(tester, 6);
    await tapText(tester, 'Inicio');

    Future<void> open(String title) async {
      final bell = find.byTooltip(RegExp('^Notificaciones'));
      await tester.ensureVisible(bell);
      await tester.pumpAndSettle();
      await tester.tap(bell);
      await tester.pumpAndSettle();
      await tapText(tester, title);
    }

    await open('Luis tiene una pregunta');
    expect(find.byType(QuestionsScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Nueva oferta');
    expect(find.byType(OffersScreen), findsOneWidget);
    await tapText(tester, 'Inicio');
    expect(find.byType(HomeScreen), findsOneWidget);
    await open('Servicio confirmado');
    expect(find.byType(HistoryScreen), findsOneWidget);
  });

  testWidgets('Lo nuevo no se desborda en pantalla chica con letra grande', (
    tester,
  ) async {
    await startApp(tester, size: const Size(320, 568), textScale: 1.3);
    await login(tester);
    await _reserve(tester);
    await _wait(tester, 3);
    await tapText(tester, 'Inicio');
    expect(tester.takeException(), isNull);
  });
}
