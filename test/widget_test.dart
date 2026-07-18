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
}
