import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/tinaco_data.dart';

/// Habla con la REST API de Firebase Realtime Database del proyecto
/// "app-tinaco" (el mismo que usa la app iOS de TinacoApp), bajo el
/// nodo "tinaco". No usa el SDK nativo de Firebase: como solo
/// necesitamos leer/escribir un puñado de valores, una petición HTTP
/// simple evita tener que registrar una app Android nueva en el
/// proyecto de Firebase.
class TinacoService {
  TinacoService({
    this.databaseUrl = 'https://app-tinaco-default-rtdb.firebaseio.com',
    this.pollInterval = const Duration(seconds: 3),
  });

  final String databaseUrl;
  final Duration pollInterval;

  Uri get _tinacoUrl => Uri.parse('$databaseUrl/tinaco.json');

  /// Emite el estado del tinaco cada [pollInterval], mientras alguien
  /// esté escuchando el stream.
  Stream<TinacoData> watch() {
    late final StreamController<TinacoData> controller;
    Timer? timer;

    Future<void> tick() async {
      try {
        final response = await http.get(_tinacoUrl).timeout(const Duration(seconds: 8));
        if (response.statusCode == 200 && response.body != 'null') {
          final json = jsonDecode(response.body) as Map<String, dynamic>;
          controller.add(TinacoData.fromJson(json));
        }
      } catch (_) {
        // Sin conexión o Firebase no disponible: se mantiene el último
        // valor conocido en la UI y se reintenta en el siguiente tick.
      }
    }

    controller = StreamController<TinacoData>(
      onListen: () {
        tick();
        timer = Timer.periodic(pollInterval, (_) => tick());
      },
      onCancel: () => timer?.cancel(),
    );

    return controller.stream;
  }
}
