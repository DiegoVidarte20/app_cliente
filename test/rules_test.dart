import 'package:app_cliente/features/orders/domain/contact_guard.dart';
import 'package:app_cliente/features/orders/domain/payment.dart';
import 'package:app_cliente/features/orders/domain/technician.dart';
import 'package:app_cliente/features/orders/presentation/offers_screen.dart';
import 'package:app_cliente/features/orders/presentation/payment_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

const _simulate = 'Simular siguiente paso ›';

Future<void> _open(WidgetTester tester) async {
  await startApp(tester);
  await login(tester);
  await tapText(tester, 'Solicitudes');
}

Future<void> _wait(WidgetTester tester, int seconds) async {
  await tester.pump(Duration(seconds: seconds));
  await tester.pumpAndSettle();
}

/// Marco trabajando, con una ampliación por decidir.
Future<void> _untilExtra(WidgetTester tester) async {
  await _open(tester);
  await tapText(tester, 'Ver 3 ofertas');
  await tapText(tester, 'Elegir a Marco');
  await tapText(tester, _simulate);
  await tapText(tester, _simulate);
  await tapText(tester, 'Simular ampliación ›');
  expect(find.text('Cambio de llave de paso interna'), findsOneWidget);
}

/// Pide pintar una habitación y espera la oferta de Pablo.
Future<void> _untilPainter(WidgetTester tester) async {
  await tapText(tester, 'Pintura');
  await tapText(tester, 'Una habitación');
  await tapText(tester, 'Siguiente');
  await tapText(tester, 'La pongo yo');
  await tapText(tester, 'Siguiente');
  await tapText(tester, 'Seguir sin foto');
  await tapText(tester, 'Publicar y recibir ofertas');
  await _wait(tester, 5);
  expect(find.text('S/ 321.36'), findsOneWidget);
}

void main() {
  testWidgets('Aprobar la ampliación la suma al pago', (tester) async {
    await _untilExtra(tester);
    expect(find.text('+ S/ 58.85'), findsOneWidget);
    expect(find.text('S/ 164.78'), findsOneWidget);
    // El técnico no puede seguir hasta tener respuesta.
    expect(find.text(_simulate), findsNothing);
    await tapText(tester, 'Inicio');
    expect(find.text('POR APROBAR'), findsOneWidget);
    await tapText(tester, 'Fuga de agua · Baño');

    await tapText(tester, 'Aprobar');
    await tapText(tester, _simulate);
    expect(find.byType(PaymentScreen), findsOneWidget);
    expect(find.text('S/ 90.00'), findsOneWidget);
    expect(find.text('S/ 50.00'), findsOneWidget);
    expect(find.text('S/ 24.78'), findsOneWidget);
    await tapText(tester, 'Ya pagué S/ 152.28');
    await tapText(tester, 'Ahora no');
    await tapText(tester, 'Historial');
    expect(find.text('Boleta técnico · S/ 140.00'), findsOneWidget);
    expect(find.text('Usaste S/ 12.50 de tu billetera'), findsOneWidget);
  });

  testWidgets('Rechazar la ampliación no cambia el precio', (tester) async {
    await _untilExtra(tester);
    await tapText(tester, 'Rechazar');
    expect(find.textContaining('Ampliación rechazada'), findsOneWidget);
    await tapText(tester, _simulate);
    expect(find.text('Ya pagué S/ 93.43'), findsOneWidget);
  });

  testWidgets('El adelanto se paga al elegir y se resta al final', (
    tester,
  ) async {
    await startApp(tester);
    await login(tester);
    await _untilPainter(tester);
    expect(find.textContaining('adelanto de S/ 96.41'), findsOneWidget);
    await tapText(tester, 'Ver perfil ›');
    await tapText(tester, 'Elegir a Pablo por S/ 321.36');
    await tapText(tester, 'Volver');
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.byType(OffersScreen), findsOneWidget);

    await tapText(tester, 'Elegir a Pablo');
    await tapText(tester, 'Pagar S/ 96.41 y elegir');
    await _wait(tester, 1);
    expect(find.text('Pablo llega en 25 min'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tapText(tester, _simulate);
    }
    // 321.36 − 12.50 − 96.41
    expect(find.text('Falta pagar'), findsOneWidget);
    await tapText(tester, 'Ya pagué S/ 212.45');
    await tapText(tester, 'Ahora no');
    expect(find.text('Pagaste S/ 308.86 · boleta enviada'), findsOneWidget);
  });

  testWidgets('Las preguntas no dejan enviar teléfonos', (tester) async {
    await _open(tester);
    await tapText(tester, 'Responder');
    await tester.enterText(find.byType(TextField), 'Llámame al 987 654 321');
    await tapText(tester, 'Enviar');
    expect(find.text(contactWarning), findsOneWidget);
    expect(find.text('Marco · 1'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Es de PVC');
    await tapText(tester, 'Enviar');
    expect(find.text(contactWarning), findsNothing);
    expect(find.text('Marco · 1'), findsNothing);
  });

  testWidgets('Tampoco el detalle ni la aclaración', (tester) async {
    await _open(tester);
    await tapText(tester, 'Ver 3 ofertas');
    await tapText(tester, 'Actualizar');
    await tester.enterText(find.byType(TextField).first, 'mi wsp es el de PSI');
    await tester.pump();
    expect(find.text(contactWarning), findsOneWidget);
    expect(isEnabled(tester, 'Publicar actualización'), isFalse);
    await tapText(tester, 'Descartar');

    await tapText(tester, 'Inicio');
    await tapText(tester, 'Gasfitería');
    await tapText(tester, 'Terma');
    await tester.enterText(find.byType(TextField), 'mi cel 987654321');
    await tester.pump();
    expect(isEnabled(tester, 'Siguiente'), isFalse);
  });

  testWidgets('Las ofertas se marcan hasta que el técnico las revisa', (
    tester,
  ) async {
    await _open(tester);
    await tapText(tester, 'Ver 3 ofertas');
    await tapText(tester, 'Actualizar');
    await tester.enterText(find.byType(TextField).first, 'Tubería de PVC.');
    await tester.pump();
    await tapText(tester, 'Publicar actualización');
    expect(find.text('HECHA ANTES DE TU CAMBIO'), findsNWidgets(3));
    await _wait(tester, 7);
    expect(find.text('HECHA ANTES DE TU CAMBIO'), findsNothing);
    expect(find.text('CONFIRMADA V2'), findsNWidgets(3));
    // Daniel subió 8 %: de 102 a 110 de mano de obra.
    expect(find.text('S/ 135.96'), findsOneWidget);
  });

  testWidgets('Cancelar con el técnico en camino queda en el perfil', (
    tester,
  ) async {
    await _open(tester);
    await tapText(tester, 'Ver 3 ofertas');
    await tapText(tester, 'Elegir a Marco');
    await tapText(tester, 'Cancelar');
    expect(find.textContaining('queda anotada en tu perfil'), findsOneWidget);
    await tapText(tester, 'Sí, cancelar');
    await tapText(tester, 'Perfil');
    expect(find.text('1 cancelación con el técnico en camino'), findsOneWidget);
  });

  testWidgets('Cancelar una solicitud sin técnico no cuenta', (tester) async {
    await _open(tester);
    await tapText(tester, 'Ver 3 ofertas');
    await tapText(tester, 'Cancelar solicitud');
    await tapText(tester, 'Sí, cancelar');
    await tapText(tester, 'Perfil');
    expect(find.textContaining('técnico en camino'), findsNothing);
  });

  testWidgets('Nada se desborda en pantalla chica con letra grande', (
    tester,
  ) async {
    await startApp(tester, size: const Size(320, 568), textScale: 1.3);
    await login(tester);
    await _untilPainter(tester);
    await tapText(tester, 'Elegir a Pablo');
    await tapText(tester, 'Pagar S/ 96.41 y elegir');
    await _wait(tester, 1);
    await tapText(tester, _simulate);
    await tapText(tester, _simulate);
    await tapText(tester, 'Simular ampliación ›');
    await tapText(tester, 'Aprobar');
    await tapText(tester, _simulate);
    expect(find.byType(PaymentScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('El adelanto empieza pasando los S/ 300', () {
    expect(PaymentBreakdown.advanceFor(30000), 0);
    expect(PaymentBreakdown.advanceFor(30001), 9000);
    final p = PaymentBreakdown(
      price: 32136,
      level: TechnicianLevel.base,
      walletBalance: 1250,
      advance: 9641,
    );
    expect(p.total + p.advance + p.wallet, p.price);
    expect(p.paid, 30886);
  });

  test('Qué cuenta como dato de contacto', () {
    for (final text in [
      '987654321',
      'al 987 654 321',
      '01-444-5566',
      'escríbeme al WhatsApp',
      'por wasap',
      'mi wsp',
    ]) {
      expect(sharesContact(text), isTrue, reason: text);
    }
    for (final text in [
      'Son 3 ambientes y 2 baños',
      'La pared mide 250 x 300 cm',
      'Dpto 502, edificio de 1998',
    ]) {
      expect(sharesContact(text), isFalse, reason: text);
    }
  });
}
