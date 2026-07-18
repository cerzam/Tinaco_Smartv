import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smartdrip_tv/main.dart';

/// Los tests corren en el viewport real de un Android TV 1080p: 1920x1080
/// físicos a 320dpi (densidad xhdpi, factor 2.0) = 960x540 dp lógicos.
/// Usar el tamaño de teléfono por defecto oculta overflows que sí
/// aparecen en el emulador/dispositivo real.
Future<void> _pumpTvApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1920, 1080);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SmartDripApp());
}

void main() {
  testWidgets('Sidebar muestra las 5 secciones', (WidgetTester tester) async {
    await _pumpTvApp(tester);

    expect(find.text('Inicio'), findsOneWidget);
    expect(find.text('Monitoreo'), findsOneWidget);
    expect(find.text('Control'), findsOneWidget);
    expect(find.text('Historial'), findsOneWidget);
    expect(find.text('Configuración'), findsOneWidget);
  });

  testWidgets('Inicio muestra el panel principal con datos de ejemplo', (
    WidgetTester tester,
  ) async {
    await _pumpTvApp(tester);

    expect(find.text('PANEL PRINCIPAL'), findsOneWidget);
    expect(find.text('98%'), findsWidgets);
    expect(find.text('9 cm'), findsOneWidget);
  });

  testWidgets('Tocar una sección cambia el contenido activo', (
    WidgetTester tester,
  ) async {
    await _pumpTvApp(tester);

    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();

    expect(find.text('Historial'), findsNWidgets(2));
    expect(find.text('Consumo de agua'.toUpperCase()), findsOneWidget);
  });
}
