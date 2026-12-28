import 'package:app_cliente/features/auth/presentation/login_phone_screen.dart';
import 'package:app_cliente/features/orders/presentation/orders_screen.dart';
import 'package:app_cliente/features/orders/presentation/payment_screen.dart';
import 'package:app_cliente/features/orders/presentation/rating_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'helpers.dart';

const _simulate = 'Simular siguiente paso ›';
const _offline = 'No se pudo conectar';

Future<void> _untilPayment(WidgetTester tester) async {
  await tapText(tester, 'Solicitudes');
  await tapText(tester, 'Ver 3 ofertas');
  await tapText(tester, 'Elegir a Marco');
  for (var i = 0; i < 3; i++) {
    await tapText(tester, _simulate);
  }
  expect(find.byType(PaymentScreen), findsOneWidget);
}

Future<void> _goTo(WidgetTester tester, String location) async {
  GoRouter.of(tester.element(find.byType(Scaffold).last)).go(location);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('La solicitud conserva la dirección elegida', (tester) async {
    await startApp(tester);
    await login(tester);
    await tapText(tester, 'Cerrajería');
    await tapText(tester, 'Apertura');
    await tapText(tester, 'Siguiente');
    await tapText(tester, 'Estoy afuera');
    await tapText(tester, 'Siguiente');
    await tapText(tester, 'Seguir sin foto');
    await tapText(tester, 'Cambiar');
    await tapText(tester, 'Agregar dirección');
    await tester.enterText(find.byType(TextField).at(0), 'Casa de mamá');
    await tester.enterText(find.byType(TextField).at(1), 'Jr. Lima 100, Surco');
    await tester.pump();
    await tapText(tester, 'Guardar dirección');
    await tapText(tester, 'Publicar y recibir ofertas');
    expect(find.text('Casa de mamá'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tapText(tester, 'Elegir a Luis');
    expect(find.text('Luis llega en 25 min'), findsOneWidget);
    expect(find.text('Casa de mamá'), findsOneWidget);
  });

  testWidgets('El historial empieza en cero al cambiar de año', (tester) async {
    await startApp(tester, now: DateTime(2027, 1, 1, 10));
    await login(tester);
    await tapText(tester, 'Historial');
    expect(find.text('0 servicios'), findsNWidgets(2));
    expect(find.text('Limpieza de departamento'), findsOneWidget);
  });

  testWidgets('No se elige una oferta sin confirmar', (tester) async {
    await startApp(tester);
    await login(tester);
    await tapText(tester, 'Solicitudes');
    await tapText(tester, 'Ver 3 ofertas');
    await tapText(tester, 'Actualizar');
    await tester.enterText(find.byType(TextField).first, 'Tubería de PVC.');
    await tester.pump();
    await tapText(tester, 'Publicar actualización');
    expect(isEnabled(tester, 'Elegir a Marco'), isFalse);
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(isEnabled(tester, 'Elegir a Marco'), isTrue);
  });

  testWidgets('Si el pago o la calificación fallan, se reintenta', (
    tester,
  ) async {
    await startApp(tester, simulateFailures: true);
    await login(tester);
    await _untilPayment(tester);
    await tapText(tester, 'Ya pagué S/ 93.43');
    expect(find.textContaining(_offline), findsOneWidget);
    expect(isEnabled(tester, 'Ya pagué S/ 93.43'), isTrue);
    await tapText(tester, 'Ya pagué S/ 93.43');

    await tester.tap(find.byTooltip('5 estrellas'));
    await tester.pump();
    await tapText(tester, 'Enviar calificación');
    expect(find.textContaining(_offline), findsOneWidget);
    await tapText(tester, 'Enviar calificación');
    expect(find.byType(OrdersScreen), findsOneWidget);
  });

  testWidgets('No se puede salir mientras se paga', (tester) async {
    await startApp(tester);
    await login(tester);
    await _untilPayment(tester);
    await tester.tap(find.text('Ya pagué S/ 93.43'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byTooltip('Volver'));
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(PaymentScreen), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(RatingScreen), findsOneWidget);
  });

  testWidgets('Se puede calificar después', (tester) async {
    await startApp(tester);
    await login(tester);
    await _untilPayment(tester);
    await tapText(tester, 'Ya pagué S/ 93.43');
    await tapText(tester, 'Ahora no');
    await tapText(tester, 'Calificar');
    expect(find.text('Califica tu servicio'), findsOneWidget);
    await tester.tap(find.byTooltip('4 estrellas'));
    await tester.pump();
    await tapText(tester, 'Enviar calificación');
    expect(find.byType(OrdersScreen), findsOneWidget);
    expect(find.text('Calificar'), findsNothing);
  });

  testWidgets('Sin sesión toda ruta lleva al login', (tester) async {
    await startApp(tester);
    for (final route in ['/', '/perfil', '/solicitud/fuga/pago']) {
      await _goTo(tester, route);
      expect(find.byType(LoginPhoneScreen), findsOneWidget, reason: route);
    }
  });

  testWidgets('Una ruta que no aplica lleva a Mis solicitudes', (tester) async {
    await startApp(tester);
    await login(tester);
    for (final route in [
      '/solicitud/fuga/pago',
      '/solicitud/fuga/calificar',
      '/solicitud/fuga/disputa',
      '/solicitud/fuga/tecnico/nadie',
      '/solicitudes/fuga/chat',
    ]) {
      await _goTo(tester, route);
      expect(find.byType(OrdersScreen), findsOneWidget, reason: route);
      expect(tester.takeException(), isNull);
    }
  });
}
