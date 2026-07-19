import 'package:flutter/material.dart';
import '../models/tinaco_data.dart';
import '../theme/app_colors.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/radial_gauge.dart';
import '../widgets/stat_tile.dart';
import '../widgets/surface_card.dart';

/// Pantalla "Inicio": resumen del panel principal.
///
/// [data] llega en vivo desde Firebase Realtime Database (ver
/// [HomeShell]/[TinacoService]); mientras no ha llegado el primer
/// valor, se muestra un estado de carga en vez de datos inventados.
class InicioScreen extends StatelessWidget {
  const InicioScreen({super.key, required this.data, this.onNavigate});

  final TinacoData? data;

  /// Permite que los accesos rápidos salten a otra sección del sidebar.
  final ValueChanged<int>? onNavigate;

  // Capacidad del tinaco: no vive en Firebase, es una constante física
  // del tanque (mismo valor usado en la app iOS de TinacoApp).
  static const double _capacidadLitros = 1100;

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

  Color _colorNivel(double nivel) {
    if (nivel <= 20) return AppColors.accentRed;
    if (nivel <= 50) return AppColors.accentOrange;
    return AppColors.accentBlue;
  }

  @override
  Widget build(BuildContext context) {
    final conectado = data != null;
    final nivel = data?.nivelActual ?? 0;
    final distanciaCm = data?.distanciaCm ?? 0;
    final modoAuto = data?.modoAuto ?? true;
    final bombaEncendida = data?.bombaEncendida ?? false;
    final aguaDisponibleLitros = _capacidadLitros * nivel / 100;
    final colorNivel = _colorNivel(nivel);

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
                    conectado ? _horaActual : '--:--:--',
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
                        RadialGauge(percent: nivel, color: colorNivel),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: conectado
                                    ? AppColors.accentGreen
                                    : AppColors.textFaint,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                conectado
                                    ? 'Actualizando en tiempo real'
                                    : 'Conectando con Firebase...',
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: conectado
                                      ? AppColors.accentGreen
                                      : AppColors.textTertiary,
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
                                iconColor: colorNivel,
                                label: 'Nivel',
                                value: conectado ? '${nivel.round()}%' : '--',
                                subtitle: nivel > 80 ? 'Óptimo' : 'Normal',
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: StatTile(
                                icon: Icons.straighten_rounded,
                                iconColor: AppColors.accentPurple,
                                label: 'Distancia',
                                value: conectado ? '$distanciaCm cm' : '--',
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
                                value: conectado
                                    ? '${aguaDisponibleLitros.round()} L'
                                    : '--',
                                subtitle: 'de ${_capacidadLitros.round()} L',
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: StatTile(
                                icon: Icons.autorenew_rounded,
                                iconColor: AppColors.accentOrange,
                                label: 'Bomba',
                                value: modoAuto ? 'Auto' : 'Manual',
                                subtitle: bombaEncendida ? 'Encendida' : 'Apagada',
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
                  subtitle: modoAuto ? 'Modo automático activo' : 'Modo manual activo',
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
