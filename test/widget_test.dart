import 'package:flutter_test/flutter_test.dart';

import 'package:smartdrip_tv/main.dart';

void main() {
  testWidgets('Sidebar muestra las 5 secciones', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartDripApp());

    expect(find.text('Inicio'), findsWidgets);
    expect(find.text('Monitoreo'), findsOneWidget);
    expect(find.text('Control'), findsOneWidget);
    expect(find.text('Historial'), findsOneWidget);
    expect(find.text('Configuración'), findsOneWidget);
  });

  testWidgets('Tocar una sección cambia el contenido activo', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SmartDripApp());

    // Al inicio, "Inicio" es el título de la pantalla (además del ítem del sidebar).
    expect(find.text('Inicio'), findsNWidgets(2));

    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();

    // Ahora el título de la pantalla debe ser "Historial".
    expect(find.text('Historial'), findsNWidgets(2));
    expect(find.text('Consumo de agua'.toUpperCase()), findsOneWidget);
  });
}
