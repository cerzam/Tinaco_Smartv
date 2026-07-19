import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smartdrip_tv/main.dart';
import 'package:smartdrip_tv/models/tinaco_data.dart';
import 'package:smartdrip_tv/services/tinaco_service.dart';
import 'package:smartdrip_tv/widgets/segmented_toggle.dart';

/// Servicio de Firebase simulado para los tests: nunca hace peticiones
/// HTTP reales (ni de lectura ni de escritura), para no depender de
/// red en los tests y, sobre todo, para no escribirle comandos de
/// verdad al prototipo IoT real mientras se corren las pruebas.
///
/// [push] permite simular que "llega" un nuevo valor desde Firebase
/// (el próximo tick del polling real), para probar cómo reacciona la
/// UI a un cambio de estado confirmado.
class _FakeTinacoService extends TinacoService {
  _FakeTinacoService([this._initial]);

  final TinacoData? _initial;
  final _controller = StreamController<TinacoData>();

  @override
  Stream<TinacoData> watch() {
    final initial = _initial;
    if (initial != null) {
      scheduleMicrotask(() => _controller.add(initial));
    }
    return _controller.stream;
  }

  void push(TinacoData data) => _controller.add(data);

  @override
  Future<bool> setBomba(bool encendida) async => true;

  @override
  Future<bool> setModo({required bool automatico}) async => true;

  @override
  Future<bool> solicitarActualizacion() async => true;
}

const _datosPrueba = TinacoData(
  nivelActual: 98,
  distanciaCm: 9,
  bombaEncendida: false,
  modoAuto: true,
  solicitarActualizacion: false,
);

/// Los tests corren en el viewport real de un Android TV 1080p: 1920x1080
/// físicos a 320dpi (densidad xhdpi, factor 2.0) = 960x540 dp lógicos.
/// Usar el tamaño de teléfono por defecto oculta overflows que sí
/// aparecen en el emulador/dispositivo real.
Future<_FakeTinacoService> _pumpTvApp(
  WidgetTester tester, {
  TinacoData? data = _datosPrueba,
}) async {
  final service = _FakeTinacoService(data);
  tester.view.physicalSize = const Size(1920, 1080);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(SmartDripApp(tinacoService: service));
  // Deja que el primer valor del stream (entregado por microtask) llegue.
  await tester.pump();
  return service;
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

  testWidgets('Inicio muestra el panel principal con datos en vivo', (
    WidgetTester tester,
  ) async {
    await _pumpTvApp(tester);

    expect(find.text('PANEL PRINCIPAL'), findsOneWidget);
    expect(find.text('98%'), findsWidgets);
    expect(find.text('9 cm'), findsOneWidget);
  });

  testWidgets('Inicio muestra estado de conexión mientras no hay datos', (
    WidgetTester tester,
  ) async {
    await _pumpTvApp(tester, data: null);

    expect(find.text('Conectando con Firebase...'), findsOneWidget);
    expect(find.text('--:--:--'), findsOneWidget);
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

  testWidgets('Monitoreo refleja el sensor real y permite forzar una lectura', (
    WidgetTester tester,
  ) async {
    final service = await _pumpTvApp(tester);

    await tester.tap(find.text('Monitoreo'));
    await tester.pumpAndSettle();

    expect(find.text('SENSOR EN VIVO'), findsOneWidget);
    expect(find.text('9 cm'), findsWidgets);
    expect(find.text('En línea'), findsOneWidget);
    expect(find.text('Actualizar ahora'), findsOneWidget);

    await tester.tap(find.text('Actualizar ahora'));
    await tester.pump();
    expect(find.text('Esperando al sensor...'), findsOneWidget);

    // El "ESP" confirma la solicitud y luego la resetea al terminar de medir.
    service.push(const TinacoData(
      nivelActual: 98,
      distanciaCm: 9,
      bombaEncendida: false,
      modoAuto: true,
      solicitarActualizacion: true,
    ));
    await tester.pump();
    expect(find.text('Esperando al sensor...'), findsOneWidget);

    service.push(const TinacoData(
      nivelActual: 98,
      distanciaCm: 12,
      bombaEncendida: false,
      modoAuto: true,
      solicitarActualizacion: false,
    ));
    await tester.pump();

    expect(find.text('Actualizar ahora'), findsOneWidget);
    expect(find.text('12 cm'), findsWidgets);
  });

  testWidgets('Control refleja el estado real y escribe cambios a Firebase', (
    WidgetTester tester,
  ) async {
    final service = await _pumpTvApp(tester);

    await tester.tap(find.text('Control'));
    await tester.pumpAndSettle();

    final powerButton = find.byKey(const Key('power-button'));

    expect(find.text('BOMBA DE AGUA'), findsOneWidget);
    expect(find.descendant(of: powerButton, matching: find.text('Encender bomba')),
        findsOneWidget);
    expect(find.text('Apagada'), findsOneWidget);

    // En modo Automático (dato real) el botón está deshabilitado: no enciende.
    await tester.tap(powerButton, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Apagada'), findsOneWidget);

    // Tocar "Manual" dispara la escritura a Firebase (fire-and-forget); el
    // cambio se refleja cuando "llega" el siguiente valor real (simulado
    // aquí con service.push). Se invoca el callback directamente porque el
    // toggle vive dentro de varias capas de Material/Overlay y el hit-test
    // del entorno de test no siempre resuelve el tap al widget correcto.
    tester.widget<SegmentedToggle>(find.byType(SegmentedToggle)).onChanged(1);
    await tester.pump();
    service.push(const TinacoData(
      nivelActual: 98,
      distanciaCm: 9,
      bombaEncendida: false,
      modoAuto: false,
      solicitarActualizacion: false,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Cambia a modo manual para controlar la bomba directamente'),
        findsNothing);

    await tester.tap(powerButton, warnIfMissed: false);
    await tester.pump();
    service.push(const TinacoData(
      nivelActual: 98,
      distanciaCm: 9,
      bombaEncendida: true,
      modoAuto: false,
      solicitarActualizacion: false,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Encendida'), findsOneWidget);
    expect(find.descendant(of: powerButton, matching: find.text('Apagar bomba')),
        findsOneWidget);
  });

  testWidgets('Historial muestra el resumen de consumo y las gráficas', (
    WidgetTester tester,
  ) async {
    await _pumpTvApp(tester);

    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();

    expect(find.text('CONSUMO DE AGUA'), findsOneWidget);
    expect(find.text('792 L'), findsOneWidget);
    expect(find.text('3,168 L'), findsOneWidget);
    expect(find.text('1,100 L'), findsOneWidget);
    expect(find.text('Nivel por día — última semana'.toUpperCase()), findsOneWidget);
    expect(find.text('Nivel por semana — último mes'.toUpperCase()), findsOneWidget);
  });

  testWidgets('Configuración permite ajustar altura del tinaco y alternar switches', (
    WidgetTester tester,
  ) async {
    await _pumpTvApp(tester);

    await tester.tap(find.text('Configuración'));
    await tester.pumpAndSettle();

    expect(find.text('PARÁMETROS DEL SISTEMA'), findsOneWidget);
    expect(find.text('120 cm'), findsOneWidget);
    expect(find.text('Conectado'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pump();
    expect(find.text('125 cm'), findsOneWidget);
  });
}
