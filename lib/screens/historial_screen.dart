import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/bar_chart_card.dart';
import '../widgets/summary_tile.dart';
import '../widgets/surface_card.dart';

/// Pantalla "Historial": consumo estimado y nivel por día/semana.
///
/// El historial diario/semanal no se guarda en Firebase (tampoco en la
/// app iOS de TinacoApp, que lo genera localmente): solo el último
/// punto de cada gráfica usa el [nivelActual] real; el resto son datos
/// de ejemplo fijos.
class HistorialScreen extends StatelessWidget {
  const HistorialScreen({super.key, required this.nivelActual});

  final double? nivelActual;

  static const double _capacidadLitros = 1100;

  @override
  Widget build(BuildContext context) {
    final nivel = nivelActual ?? 0;
    final aguaDisponible = (_capacidadLitros * nivel / 100).round();
    final historialSemana = <double>[72, 68, 75, 60, 55, 80, nivel];
    final historialMes = <double>[70, 65, 58, nivel];

    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 18, 28, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: ScreenHeader(kicker: 'Consumo de agua', title: 'Historial'),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Agua disponible ahora',
                    style: TextStyle(color: AppColors.textTertiary, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    nivelActual == null ? '-- L' : '$aguaDisponible L',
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
          SizedBox(
            height: 104,
            child: Row(
              children: [
                const Expanded(
                  child: SummaryTile(
                    label: 'Esta semana',
                    value: '792 L',
                    subtitle: 'estimado',
                    color: AppColors.accentBlue,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: SummaryTile(
                    label: 'Este mes',
                    value: '3,168 L',
                    subtitle: 'estimado',
                    color: AppColors.accentPurple,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: SummaryTile(
                    label: 'Capacidad del tinaco',
                    value: '1,100 L',
                    subtitle: nivelActual == null
                        ? 'conectando...'
                        : '${nivel.round()}% disponible',
                    color: AppColors.accentGreen,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: BarChartCard(
                    title: 'Nivel por día — última semana',
                    values: historialSemana,
                    labels: const ['L', 'M', 'M', 'J', 'V', 'S', 'D'],
                    color: AppColors.accentBlue,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: BarChartCard(
                    title: 'Nivel por semana — último mes',
                    values: historialMes,
                    labels: const ['Sem 1', 'Sem 2', 'Sem 3', 'Sem 4'],
                    color: AppColors.accentPurple,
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
