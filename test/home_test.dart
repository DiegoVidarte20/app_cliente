import 'package:app_cliente/features/history/presentation/history_screen.dart';
import 'package:app_cliente/features/home/presentation/assistant_screen.dart';
import 'package:app_cliente/features/home/presentation/home_screen.dart';
import 'package:app_cliente/features/home/presentation/notifications_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('Abrir una notificación la marca como leída', (tester) async {
    await startApp(tester);
    await login(tester);

    await tester.tap(find.byTooltip('Notificaciones, 2 sin leer'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsScreen), findsOneWidget);

    await tapText(tester, 'Rosita · Limpieza');
    expect(find.byType(AssistantScreen), findsOneWidget);

    await tapText(tester, 'No, gracias');
    expect(find.byType(NotificationsScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Notificaciones, 1 sin leer'), findsOneWidget);
  });

  testWidgets('Las pestañas cambian de pantalla', (tester) async {
    await startApp(tester);
    await login(tester);
    await tapText(tester, 'Historial');
    expect(find.text('BILLETERA CHAMBA'), findsOneWidget);
    await tapText(tester, 'Inicio');
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Tocar la billetera abre el historial', (tester) async {
    await startApp(tester);
    await login(tester);
    await tapText(tester, 'S/ 12.50');
    expect(find.byType(HistoryScreen), findsOneWidget);
    await tapText(tester, 'Inicio');
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Un asistente sin ofertas solo avisa', (tester) async {
    await startApp(tester);
    await login(tester);
    await tapText(tester, 'Don Carlos');
    expect(find.text('Don Carlos no tiene ofertas por ahora'), findsOneWidget);
    expect(find.byType(AssistantScreen), findsNothing);
  });
}
