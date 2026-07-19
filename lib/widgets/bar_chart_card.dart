import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'surface_card.dart';

/// Tarjeta con gráfica de barras (nivel por día / nivel por semana).
class BarChartCard extends StatelessWidget {
  const BarChartCard({
    super.key,
    required this.title,
    required this.values,
    required this.labels,
    required this.color,
  });

  final String title;
  final List<double> values;
  final List<String> labels;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final maximo = values.isEmpty
        ? 100.0
        : values.reduce((a, b) => a > b ? a : b).clamp(1, double.infinity);

    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textTertiary,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List.generate(values.length, (i) {
                final isUltimo = i == values.length - 1;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      children: [
                        Text(
                          '${values[i].round()}%',
                          style: const TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 9,
                            fontFamily: 'monospace',
                          ),
                        ),
                        const SizedBox(height: 4),
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: (values[i] / maximo).clamp(0.02, 1.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: isUltimo ? 1.0 : 0.4),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          i < labels.length ? labels[i] : '',
                          style: const TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 9,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
