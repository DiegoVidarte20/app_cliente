import 'package:app_cliente/features/home/presentation/home_screen.dart';
import 'package:app_cliente/features/orders/presentation/offers_screen.dart';
import 'package:app_cliente/features/request/domain/request_draft.dart';
import 'package:app_cliente/features/request/domain/service_category.dart';
import 'package:app_cliente/features/request/presentation/new_request_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

Future<void> _untilPhotos(WidgetTester tester) async {
  await tapText(tester, 'Pedir ahora');
  await tapText(tester, 'Gasfitería');
  await tapText(tester, 'Siguiente');
  await tapText(tester, 'Fuga de agua');
  await tester.enterText(find.byType(TextField), 'Gotea por la llave de paso');
  await tapText(tester, 'Siguiente');
  await tapText(tester, 'Baño');
  await tapText(tester, 'Siguiente');
}

void main() {
  testWidgets('Los 5 pasos, con foto, hasta publicar', (tester) async {
    await startApp(tester);
    await login(tester);
    await tapText(tester, 'Pedir ahora');
    expect(isEnabled(tester, 'Siguiente'), isFalse);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();

    await _untilPhotos(tester);
    expect(isEnabled(tester, 'Siguiente'), isFalse);
    await tapText(tester, 'Añadir');
    await tapText(tester, 'Tomar foto');
    expect(find.byTooltip('Quitar foto 1'), findsOneWidget);
    expect(find.text('Seguir sin foto'), findsNothing);
    await tapText(tester, 'Siguiente');

    expect(find.text('Gasfitería · Fuga de agua · Baño'), findsOneWidget);
    expect(find.text('1 foto · "Gotea por la llave de paso"'), findsOneWidget);
    await tapText(tester, 'Publicar y recibir ofertas');
    expect(find.byType(NewRequestScreen), findsNothing);
    expect(find.byType(OffersScreen), findsOneWidget);
  });

  testWidgets('Se puede quitar la foto y seguir sin ella', (tester) async {
    await startApp(tester);
    await login(tester);
    await _untilPhotos(tester);
    await tapText(tester, 'Añadir');
    await tapText(tester, 'Elegir de la galería');
    await tester.tap(find.byTooltip('Quitar foto 1'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Seguir sin foto');
    expect(find.textContaining('Sin fotos'), findsOneWidget);
  });

  testWidgets('Tocar la foto la abre en grande', (tester) async {
    await startApp(tester);
    await login(tester);
    await _untilPhotos(tester);
    await tapText(tester, 'Añadir');
    await tapText(tester, 'Tomar foto');

    await tester.tap(find.bySemanticsLabel('Ver foto 1'));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);

    await tester.tap(find.byTooltip('Cerrar foto'));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
    expect(find.byTooltip('Quitar foto 1'), findsOneWidget);
  });

  testWidgets('Programar pide día y bloque antes de publicar', (tester) async {
    await startApp(tester);
    await login(tester);
    await tapText(tester, 'Programar');
    await tapText(tester, 'Pintura');
    await tapText(tester, 'Siguiente');
    await tapText(tester, 'Una habitación');
    await tapText(tester, 'Siguiente');
    expect(find.text('¿Quién pone la pintura?'), findsOneWidget);
    await tapText(tester, 'La pongo yo');
    await tapText(tester, 'Siguiente');
    await tapText(tester, 'Seguir sin foto');
    expect(isEnabled(tester, 'Publicar y recibir ofertas'), isFalse);

    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day + 1);
    await tapText(tester, 'Programar');
    await tapText(tester, VisitSlot.dayLabel(day));
    expect(find.text('2 p. m. – 6 p. m.'), findsOneWidget);
    await tapText(tester, 'Tarde');
    await tapText(tester, 'Listo');
    expect(find.text('${VisitSlot.dayLabel(day)} · tarde'), findsOneWidget);
    expect(isEnabled(tester, 'Publicar y recibir ofertas'), isTrue);
  });

  testWidgets('El botón atrás del celular retrocede un paso', (tester) async {
    await startApp(tester);
    await login(tester);
    await tapText(tester, 'Limpieza');
    expect(find.text('Limpieza · paso 2 de 5'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Elige categoría · paso 1 de 5'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(NewRequestScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('No se desborda en pantalla chica con letra grande', (
    tester,
  ) async {
    await startApp(tester, size: const Size(320, 568), textScale: 1.3);
    await login(tester);
    await _untilPhotos(tester);
    await tapText(tester, 'Seguir sin foto');
    await tapText(tester, 'Programar');
    expect(find.text('Programa la visita'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('Cambiar de categoría borra las respuestas', () {
    final draft = const RequestDraft()
        .withCategory(ServiceCategory.gasfiteria)
        .copyWith(firstAnswer: 'Terma', secondAnswer: 'Baño')
        .withCategory(ServiceCategory.pintura);
    expect(draft.firstAnswer, isNull);
    expect(draft.secondAnswer, isNull);
  });

  test('El título lleva la categoría solo cuando hace falta', () {
    String title(ServiceCategory c) => const RequestDraft()
        .withCategory(c)
        .copyWith(
          firstAnswer: c.first.options.first,
          secondAnswer: c.second.options[1],
        )
        .title;
    expect(title(ServiceCategory.gasfiteria), 'Fuga de agua · Baño');
    expect(title(ServiceCategory.limpieza), 'Limpieza · Regular · 50–80 m²');
  });
}
