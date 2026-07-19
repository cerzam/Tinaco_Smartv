import 'dart:async';
import 'package:flutter/material.dart';
import '../models/tinaco_data.dart';
import '../theme/app_colors.dart';
import '../widgets/sparkline.dart';
import '../widgets/status_row.dart';
import '../widgets/surface_card.dart';

/// Pantalla "Monitoreo": sensor en vivo + estado del sistema.
///
/// [data] llega en vivo desde Firebase Realtime Database (ver
/// [HomeShell]/[TinacoService]). "Actualizar ahora" escribe
/// `solicitar_actualizacion: true`; el ESP8266 mide y resetea ese
/// campo a `false` cuando termina, lo que esta pantalla detecta en el
/// siguiente valor de [data] para quitar el estado de carga.
class MonitoreoScreen extends StatefulWidget {
  const MonitoreoScreen({super.key, required this.data, required this.onActualizar});

  final TinacoData? data;
  final Future<bool> Function() onActualizar;

  @override
  State<MonitoreoScreen> createState() => _MonitoreoScreenState();
}

class _MonitoreoScreenState extends State<MonitoreoScreen> {
  static const List<double> _tendencia = [
    58, 61, 60, 64, 63, 67, 70, 69, 72, 74, 73, 76,
  ];

  bool _actualizando = false;
  Timer? _timeoutSeguridad;

  @override
  void didUpdateWidget(covariant MonitoreoScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // El ESP resetea "solicitar_actualizacion" a false al terminar de medir.
    if (_actualizando &&
        oldWidget.data?.solicitarActualizacion == true &&
        widget.data?.solicitarActualizacion == false) {
      _finalizarActualizacion();
    }
  }

  @override
  void dispose() {
    _timeoutSeguridad?.cancel();
    super.dispose();
  }

  void _finalizarActualizacion() {
    _timeoutSeguridad?.cancel();
    if (mounted) setState(() => _actualizando = false);
  }

  Future<void> _actualizarAhora() async {
    if (_actualizando) return;
    setState(() => _actualizando = true);
    await widget.onActualizar();
    // Salvaguarda por si el ESP no responde: no deja la UI trabada.
    _timeoutSeguridad = Timer(const Duration(seconds: 15), _finalizarActualizacion);
  }

  @override
  Widget build(BuildContext context) {
    final conectado = widget.data != null;
    final nivel = widget.data?.nivelActual ?? 0;
    final distanciaCm = widget.data?.distanciaCm ?? 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 18, 28, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: ScreenHeader(kicker: 'Sensor en vivo', title: 'Monitoreo'),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Intervalo de lectura',
                    style: TextStyle(color: AppColors.textTertiary, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'cada 30 s',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 6,
                  child: Column(
                    children: [
                      Expanded(
                        flex: 3,
                        child: SurfaceCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'PULSO ULTRASÓNICO — HC-SR04',
                                style: TextStyle(
                                  color: AppColors.textTertiary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const Spacer(),
                              _PulseIcon(),
                              const Spacer(),
                              Text(
                                conectado ? '$distanciaCm cm' : '-- cm',
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'DISTANCIA AL ESPEJO DE AGUA',
                                style: TextStyle(
                                  color: AppColors.textTertiary,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        flex: 2,
                        child: SurfaceCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'TENDENCIA — ÚLTIMAS 12 LECTURAS',
                                style: TextStyle(
                                  color: AppColors.textTertiary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Expanded(child: Sparkline(values: _tendencia)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 4,
                  child: Column(
                    children: [
                      Expanded(
                        child: SurfaceCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'ESTADO DEL SISTEMA',
                                style: TextStyle(
                                  color: AppColors.textTertiary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const Divider(color: AppColors.borderSubtle, height: 18),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    StatusRow(
                                      label: 'Nivel actual',
                                      value: conectado ? '${nivel.round()}%' : '--',
                                    ),
                                    StatusRow(
                                      label: 'Distancia medida',
                                      value: conectado ? '$distanciaCm cm' : '--',
                                    ),
                                    const StatusRow(
                                      label: 'Altura del tinaco',
                                      value: '120 cm',
                                    ),
                                    StatusRow(
                                      label: 'Conectividad',
                                      value: conectado ? 'En línea' : 'Sin conexión',
                                      pillColor: conectado
                                          ? AppColors.accentGreen
                                          : AppColors.accentRed,
                                    ),
                                    const StatusRow(
                                      label: 'Microcontrolador',
                                      value: 'ESP8266',
                                    ),
                                    const StatusRow(
                                      label: 'Base de datos',
                                      value: 'Firebase RTDB',
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      _RefreshButton(
                        loading: _actualizando,
                        onTap: _actualizarAhora,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Ícono concéntrico que representa el pulso del sensor ultrasónico.
class _PulseIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accentBlue.withValues(alpha: 0.25), width: 1.5),
            ),
          ),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accentBlue.withValues(alpha: 0.5), width: 1.5),
            ),
          ),
          Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.accentBlue,
            ),
          ),
        ],
      ),
    );
  }
}

class _RefreshButton extends StatefulWidget {
  const _RefreshButton({required this.loading, required this.onTap});

  final bool loading;
  final VoidCallback onTap;

  @override
  State<_RefreshButton> createState() => _RefreshButtonState();
}

class _RefreshButtonState extends State<_RefreshButton> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onFocusChange: (hasFocus) => setState(() => _hasFocus = hasFocus),
        onTap: widget.loading ? null : widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _hasFocus ? AppColors.focusRing : AppColors.borderSubtle,
              width: _hasFocus ? 2 : 1,
            ),
            boxShadow: _hasFocus
                ? [
                    BoxShadow(
                      color: AppColors.focusRing.withValues(alpha: 0.3),
                      blurRadius: 14,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              if (widget.loading)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(AppColors.accentBlue),
                  ),
                )
              else
                const Icon(Icons.refresh_rounded, size: 18, color: AppColors.accentBlue),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.loading ? 'Esperando al sensor...' : 'Actualizar ahora',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Text(
                      'Forzar nueva lectura del sensor',
                      style: TextStyle(color: AppColors.textTertiary, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
