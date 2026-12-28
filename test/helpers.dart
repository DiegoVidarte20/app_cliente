import 'dart:convert';

import 'package:app_cliente/app.dart';
import 'package:app_cliente/core/utils/clock.dart';
import 'package:app_cliente/features/orders/presentation/orders_providers.dart';
import 'package:app_cliente/features/request/data/photo_picker.dart';
import 'package:app_cliente/features/request/domain/request_draft.dart';
import 'package:app_cliente/features/request/presentation/request_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const sendLabel = 'Enviar código por WhatsApp';
const phoneField = Key('login_phone');
const dniField = Key('login_dni');

/// Devuelve siempre una imagen de 1×1, sin abrir la cámara.
class FakePhotoPicker implements PhotoPicker {
  const FakePhotoPicker();

  @override
  bool get hasCamera => true;

  @override
  Future<RequestPhoto?> pick({required bool fromCamera}) async => RequestPhoto(
    name: 'foto.png',
    bytes: base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
      '+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
    ),
  );
}

Future<void> startApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double textScale = 1,
  DateTime? now,
  bool simulateFailures = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        photoPickerProvider.overrideWithValue(const FakePhotoPicker()),
        // Los servicios de ejemplo son de 2026.
        clockProvider.overrideWithValue(
          () => now ?? DateTime(2026, 12, 28, 10),
        ),
        simulateFailuresProvider.overrideWithValue(simulateFailures),
      ],
      child: const ChambaApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> goToCode(WidgetTester tester) async {
  await tester.enterText(find.byKey(phoneField), '987654321');
  await tester.enterText(find.byKey(dniField), '45871234');
  await tester.pump();
  await tapText(tester, sendLabel);
}

Future<void> login(WidgetTester tester) async {
  await goToCode(tester);
  await tester.enterText(find.byType(TextField), '1234');
  await tester.pump();
  await tapText(tester, 'Verificar y entrar');
}

/// Baja hasta el texto si hace falta y lo toca.
Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

bool isEnabled(WidgetTester tester, String label) => tester
    .widget<FilledButton>(find.widgetWithText(FilledButton, label))
    .enabled;
