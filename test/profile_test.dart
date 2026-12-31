import 'package:app_cliente/features/auth/presentation/login_phone_screen.dart';
import 'package:app_cliente/features/history/presentation/history_screen.dart';
import 'package:app_cliente/features/profile/domain/saved_card.dart';
import 'package:app_cliente/features/profile/presentation/add_card_screen.dart';
import 'package:app_cliente/features/profile/presentation/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

// Número de prueba público de Visa: no es una tarjeta real.
const _testCard = '4111111111111111';

Future<void> _open(WidgetTester tester, String tab) async {
  await startApp(tester);
  await login(tester);
  await tapText(tester, tab);
}

Future<void> _fillCard(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('card_number')), _testCard);
  await tester.enterText(find.byKey(const Key('card_expiry')), '0899');
  await tester.enterText(find.byKey(const Key('card_cvv')), '123');
  await tester.pump();
}

void main() {
  testWidgets('El historial filtra y cuadra con las boletas', (tester) async {
    await _open(tester, 'Historial');
    expect(find.byType(HistoryScreen), findsOneWidget);
    expect(find.text('Boleta técnico · S/ 78.00'), findsOneWidget);
    expect(find.text('Boleta CHAMBA · S/ 13.81'), findsOneWidget);
    expect(find.text('Boleta técnico · S/ 120.00'), findsOneWidget);
    await tapText(tester, 'Limpieza');
    expect(find.text('Cambio de chapa'), findsNothing);
    expect(find.text('Limpieza de departamento'), findsOneWidget);
  });

  testWidgets('El detalle de la pensión se abre con Ver más', (tester) async {
    await _open(tester, 'Historial');
    expect(find.textContaining('Ley 32123'), findsNothing);
    await tapText(tester, 'Ver más');
    expect(find.textContaining('Ley 32123'), findsOneWidget);
    await tapText(tester, 'Ver menos');
    expect(find.textContaining('Ley 32123'), findsNothing);
  });

  testWidgets('El apodo cambia el saludo de Inicio', (tester) async {
    await _open(tester, 'Perfil');
    await tapText(tester, 'Editar');
    expect(isEnabled(tester, 'Guardar cambios'), isFalse);
    await tester.enterText(find.byKey(const Key('profile_nickname')), 'Chris');
    await tester.pump();
    await tapText(tester, 'Guardar cambios');
    await tapText(tester, 'Inicio');
    expect(find.text('Hola, Chris'), findsOneWidget);
  });

  testWidgets('Cambiar el celular pide un código', (tester) async {
    await _open(tester, 'Perfil');
    expect(find.text('DNI ••••1234 · 987 ··· 321'), findsOneWidget);
    await tapText(tester, 'Editar');
    await tester.enterText(find.byKey(const Key('profile_phone')), '912345678');
    await tester.pump();
    await tapText(tester, 'Guardar cambios');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Verifica tu celular'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '1234');
    await tester.pump();
    await tapText(tester, 'Verificar y guardar');
    expect(find.text('DNI ••••1234 · 912 ··· 678'), findsOneWidget);
  });

  testWidgets('Agregar tarjeta la deja como predeterminada', (tester) async {
    await _open(tester, 'Perfil');
    await tapText(tester, 'Métodos de pago');
    await tapText(tester, 'Agregar tarjeta');
    expect(isEnabled(tester, 'Guardar tarjeta'), isFalse);
    await tester.enterText(
      find.byKey(const Key('card_number')),
      '4111111111111112',
    );
    await tester.pump();
    expect(find.text('Revisa el número de la tarjeta'), findsOneWidget);
    await _fillCard(tester);
    await tapText(tester, 'Guardar tarjeta');
    expect(find.byType(AddCardScreen), findsNothing);
    expect(find.text('Visa ···· 1111'), findsOneWidget);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('Visa ···· 1111'), findsOneWidget);
  });

  testWidgets('El pago usa el método y la billetera del perfil', (
    tester,
  ) async {
    await _open(tester, 'Perfil');
    await tapText(tester, 'Métodos de pago');
    await tapText(tester, 'Visa ···· 4417');
    await tester.tap(find.bySemanticsLabel('Usar la billetera al pagar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Solicitudes');
    await tapText(tester, 'Ver 3 ofertas');
    await tapText(tester, 'Elegir a Marco');
    for (var i = 0; i < 3; i++) {
      await tapText(tester, 'Simular siguiente paso ›');
    }
    expect(find.text('Pagar S/ 105.93 con Visa'), findsOneWidget);

    await tapText(tester, 'Usar otra tarjeta');
    await _fillCard(tester);
    await tapText(tester, 'Guardar tarjeta');
    await tapText(tester, 'Pagar S/ 105.93 con Visa');
    await tapText(tester, 'Ahora no');
    await tapText(tester, 'Historial');
    expect(find.text('Boleta técnico · S/ 90.00'), findsOneWidget);
    expect(find.text('S/ 106'), findsOneWidget);
    expect(find.text('10 servicios'), findsOneWidget);
  });

  testWidgets('Una dirección nueva se puede usar en la solicitud', (
    tester,
  ) async {
    await _open(tester, 'Inicio');
    await tapText(tester, 'Gasfitería');
    await tapText(tester, 'Terma');
    await tapText(tester, 'Siguiente');
    await tapText(tester, 'Baño');
    await tapText(tester, 'Siguiente');
    await tapText(tester, 'Seguir sin foto');
    await tapText(tester, 'Cambiar');
    await tapText(tester, 'Agregar dirección');
    await tester.enterText(find.byType(TextField).at(0), 'Casa de mamá');
    await tester.enterText(find.byType(TextField).at(1), 'Jr. Lima 100, Surco');
    await tester.pump();
    await tapText(tester, 'Guardar dirección');
    expect(find.text('Casa de mamá'), findsOneWidget);
    expect(find.text('Edificio Los Pinos · Dpto 502'), findsNothing);
  });

  testWidgets('Pedir factura guarda el RUC', (tester) async {
    await _open(tester, 'Perfil');
    await tester.tap(find.bySemanticsLabel('Necesito factura'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '99123456789');
    await tester.pump();
    expect(isEnabled(tester, 'Guardar RUC'), isFalse);
    await tester.enterText(find.byType(TextField), '20123456789');
    await tester.pump();
    await tapText(tester, 'Guardar RUC');
    expect(find.text('RUC 20123456789'), findsOneWidget);
  });

  testWidgets('Cerrar sesión confirma y vuelve al login', (tester) async {
    await _open(tester, 'Perfil');
    await tapText(tester, 'Cerrar sesión');
    await tapText(tester, 'Volver');
    expect(find.byType(ProfileScreen), findsOneWidget);
    await tapText(tester, 'Cerrar sesión');
    await tapText(tester, 'Sí, cerrar sesión');
    expect(find.byType(LoginPhoneScreen), findsOneWidget);
    expect(find.text('45871234'), findsNothing);
  });

  testWidgets('No se desborda en pantalla chica con letra grande', (
    tester,
  ) async {
    await startApp(tester, size: const Size(320, 568), textScale: 1.3);
    await login(tester);
    await tapText(tester, 'Historial');
    await tapText(tester, 'Perfil');
    await tapText(tester, 'Editar');
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Métodos de pago');
    await tapText(tester, 'Agregar tarjeta');
    expect(find.byType(AddCardScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('Reglas de la tarjeta', () {
    final now = DateTime(2026, 12, 23);
    expect(CardRules.isValidNumber(_testCard), isTrue);
    expect(CardRules.isValidNumber('4111111111111112'), isFalse);
    expect(CardRules.brandOf('5555555555554444'), 'Mastercard');
    expect(CardRules.isValidExpiry('12/26', now: now), isTrue);
    expect(CardRules.isValidExpiry('11/26', now: now), isFalse);
    expect(CardRules.isValidExpiry('13/28', now: now), isFalse);
    expect(CardRules.isValidCvv('123', '378282246310005'), isFalse);
  });
}
