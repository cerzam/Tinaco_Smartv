/// Estado del tinaco tal como vive en Firebase Realtime Database,
/// bajo el nodo "tinaco" (mismo esquema que usa la app iOS de TinacoApp).
class TinacoData {
  const TinacoData({
    required this.nivelActual,
    required this.distanciaCm,
    required this.bombaEncendida,
    required this.modoAuto,
    required this.solicitarActualizacion,
  });

  final double nivelActual;
  final int distanciaCm;
  final bool bombaEncendida;
  final bool modoAuto;
  final bool solicitarActualizacion;

  factory TinacoData.fromJson(Map<String, dynamic> json) {
    final modo = json['modo_operacion'] as String? ?? 'automatico';
    return TinacoData(
      nivelActual: (json['nivel_actual'] as num?)?.toDouble() ?? 0,
      distanciaCm: (json['distancia_cm'] as num?)?.toInt() ?? 0,
      bombaEncendida: json['bomba_estado'] as bool? ?? false,
      modoAuto: modo == 'automatico',
      solicitarActualizacion: json['solicitar_actualizacion'] as bool? ?? false,
    );
  }

  static const vacio = TinacoData(
    nivelActual: 0,
    distanciaCm: 0,
    bombaEncendida: false,
    modoAuto: true,
    solicitarActualizacion: false,
  );
}
