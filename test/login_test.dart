import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_cliente/features/auth/presentation/login_code_screen.dart';
import 'package:app_cliente/features/auth/presentation/login_phone_screen.dart';
import 'package:app_cliente/features/auth/presentation/phone_input_formatter.dart';
import 'package:app_cliente/features/home/presentation/home_screen.dart';

import 'helpers.dart';

void main() {
  testWidgets('El botón se activa solo con celular y DNI válidos', (
    tester,
  ) async {
    await startApp(tester);
    expect(find.byType(LoginPhoneScreen), findsOneWidget);
    expect(isEnabled(tester, sendLabel), isFalse);

    await tester.enterText(find.byKey(phoneField), '887654321');
    await tester.enterText(find.byKey(dniField), '45871234');
    await tester.pump();
    expect(isEnabled(tester, sendLabel), isFalse);

    await tester.enterText(find.byKey(phoneField), '987654321');
    await tester.pump();
    expect(find.text('987 654 321'), findsWidgets);
    expect(isEnabled(tester, sendLabel), isTrue);
  });

  testWidgets('Celular, código e inicio', (tester) async {
    await startApp(tester);
    await goToCode(tester);
    expect(find.byType(LoginCodeScreen), findsOneWidget);
    expect(isEnabled(tester, 'Verificar y entrar'), isFalse);

    await tester.enterText(find.byType(TextField), '1234');
    await tester.pump();
    await tester.tap(find.text('Verificar y entrar'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Volver conserva lo escrito', (tester) async {
    await startApp(tester);
    await goToCode(tester);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginCodeScreen), findsNothing);
    expect(find.text('45871234'), findsOneWidget);
  });

  testWidgets('Reenviar aparece al terminar el contador', (tester) async {
    await startApp(tester);
    await goToCode(tester);
    expect(find.textContaining('Reenviar en 0:'), findsOneWidget);
    for (var i = 0; i < 46; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.textContaining('Reenviar en'), findsNothing);

    await tester.tapOnText(find.textRange.ofSubstring('Reenviar'));
    await tester.pump();
    expect(find.textContaining('Enviando…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Reenviar en 0:'), findsOneWidget);
  });

  testWidgets('No se desborda en pantalla chica con letra grande', (
    tester,
  ) async {
    await startApp(tester, size: const Size(320, 568), textScale: 1.3);
    await goToCode(tester);
    expect(find.byType(LoginCodeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('El celular acepta números pegados con +51', () {
    const pasted = '+51 987654321';
    final result = const PhoneInputFormatter().formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(
        text: pasted,
        selection: TextSelection.collapsed(offset: pasted.length),
      ),
    );
    expect(result.text, '987 654 321');
    expect(result.selection.end, 11);
  });
}
