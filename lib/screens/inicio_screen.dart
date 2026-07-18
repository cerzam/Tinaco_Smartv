import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/radial_gauge.dart';
import '../widgets/stat_tile.dart';
import '../widgets/surface_card.dart';

/// Pantalla "Inicio": resumen del panel principal.
///
/// Los valores son datos de ejemplo (dummy) fijos. Se conectan a
/// Firebase Realtime Database en feature/tv-firebase-read.
class InicioScreen extends StatelessWidget {
  const InicioScreen({super.key, this.onNavigate});

  /// Permite que los accesos rápidos salten a otra sección del sidebar.
  final ValueChanged<int>? onNavigate;

  // Datos de ejemplo — mismos rangos usados en la app iOS de TinacoApp.
  static const double _nivel = 98;
  static const int _distanciaCm = 9;
  static const double _aguaDisponibleLitros = 1078;
  static const double _capacidadLitros = 1100;
  static const bool _modoAuto = true;
  static const bool _bombaEncendida = false;

  String get _saludo {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Buenos días';
    if (hour < 19) return 'Buenas tardes';
    return 'Buenas noches';
  }

  String get _horaActual {
    final now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(now.hour)}:${two(now.minute)}:${two(now.second)}';
  }

  Color get _colorNivel {
    if (_nivel <= 20) return AppColors.accentRed;
    if (_nivel <= 50) return AppColors.accentOrange;
    return AppColors.accentBlue;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 18, 28, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ScreenHeader(kicker: 'Panel principal', title: _saludo),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Última lectura',
                    style: TextStyle(color: AppColors.textTertiary, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _horaActual,
                    style: const TextStyle(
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
                  flex: 4,
                  child: SurfaceCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        RadialGauge(percent: _nivel, color: _colorNivel),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.accentGreen,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Actualizando en tiempo real',
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.accentGreen,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 5,
                  child: Column(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: StatTile(
                                icon: Icons.water_drop_rounded,
                                iconColor: _colorNivel,
                                label: 'Nivel',
                                value: '${_nivel.round()}%',
                                subtitle: _nivel > 80 ? 'Óptimo' : 'Normal',
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: StatTile(
                                icon: Icons.straighten_rounded,
                                iconColor: AppColors.accentPurple,
                                label: 'Distancia',
                                value: '$_distanciaCm cm',
                                subtitle: 'Sensor HC-SR04',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: StatTile(
                                icon: Icons.water_rounded,
                                iconColor: AppColors.accentGreen,
                                label: 'Agua disponible',
                                value: '${_aguaDisponibleLitros.round()} L',
                                subtitle: 'de ${_capacidadLitros.round()} L',
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: StatTile(
                                icon: Icons.autorenew_rounded,
                                iconColor: AppColors.accentOrange,
                                label: 'Bomba',
                                value: _modoAuto ? 'Auto' : 'Manual',
                                subtitle: _bombaEncendida ? 'Encendida' : 'Apagada',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: QuickActionCard(
                  icon: Icons.access_time_rounded,
                  title: 'Ver monitoreo',
                  subtitle: 'Lectura del sensor en vivo',
                  onTap: () => onNavigate?.call(1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: QuickActionCard(
                  icon: Icons.power_settings_new_rounded,
                  title: 'Controlar bomba',
                  subtitle: _modoAuto ? 'Modo automático activo' : 'Modo manual activo',
                  onTap: () => onNavigate?.call(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: QuickActionCard(
                  icon: Icons.bar_chart_rounded,
                  title: 'Consumo del mes',
                  subtitle: '3,168 L estimados',
                  onTap: () => onNavigate?.call(3),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
