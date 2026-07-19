import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/bar_chart_card.dart';
import '../widgets/summary_tile.dart';
import '../widgets/surface_card.dart';

/// Pantalla "Historial": consumo estimado y nivel por día/semana.
///
/// Datos de ejemplo (dummy) fijos, con los mismos valores usados en la
/// app iOS de TinacoApp. Se conectan al historial real de Firebase en
/// feature/tv-firebase-read.
class HistorialScreen extends StatelessWidget {
  const HistorialScreen({super.key});

  static const double _nivelActual = 98;
  static const double _capacidadLitros = 1100;
  static const List<double> _historialSemana = [72, 68, 75, 60, 55, 80, _nivelActual];
  static const List<double> _historialMes = [70, 65, 58, _nivelActual];

  @override
  Widget build(BuildContext context) {
    final aguaDisponible = (_capacidadLitros * _nivelActual / 100).round();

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
                    '$aguaDisponible L',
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
              children: const [
                Expanded(
                  child: SummaryTile(
                    label: 'Esta semana',
                    value: '792 L',
                    subtitle: 'estimado',
                    color: AppColors.accentBlue,
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: SummaryTile(
                    label: 'Este mes',
                    value: '3,168 L',
                    subtitle: 'estimado',
                    color: AppColors.accentPurple,
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: SummaryTile(
                    label: 'Capacidad del tinaco',
                    value: '1,100 L',
                    subtitle: '98% disponible',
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
                    values: _historialSemana,
                    labels: const ['L', 'M', 'M', 'J', 'V', 'S', 'D'],
                    color: AppColors.accentBlue,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: BarChartCard(
                    title: 'Nivel por semana — último mes',
                    values: _historialMes,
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
