import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Indicador de conexión con el prototipo IoT, fijo al pie del sidebar.
class ConnectionBadge extends StatelessWidget {
  const ConnectionBadge({
    super.key,
    this.label = 'ESP8266 conectado',
    this.connected = true,
  });

  final String label;
  final bool connected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: connected ? AppColors.accentGreen : AppColors.accentRed,
            boxShadow: [
              BoxShadow(
                color: (connected ? AppColors.accentGreen : AppColors.accentRed)
                    .withValues(alpha: 0.6),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textTertiary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
