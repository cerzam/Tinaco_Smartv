import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Medidor circular del nivel del tinaco (arco degradado azul/teal,
/// puntas redondeadas), con el porcentaje en el centro.
class RadialGauge extends StatelessWidget {
  const RadialGauge({
    super.key,
    required this.percent,
    required this.color,
    this.size = 150,
  });

  final double percent; // 0..100
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _GaugePainter(percent: percent.clamp(0, 100), color: color),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${percent.round()}%',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'de capacidad',
                style: TextStyle(color: AppColors.textTertiary, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({required this.percent, required this.color});

  final double percent;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    const strokeWidth = 10.0;

    final track = Paint()
      ..color = AppColors.borderMedium
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, track);

    if (percent <= 0) return;

    // SweepGradient exige startAngle < endAngle: con percent=100 el barrido
    // completa la vuelta exacta (2*pi), así que se recorta un poco para
    // evitar que el ángulo de fin coincida con el de inicio.
    final sweep = (2 * pi * (percent / 100)).clamp(0.001, 2 * pi - 0.001);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final progress = Paint()
      ..shader = SweepGradient(
        startAngle: -pi / 2,
        endAngle: -pi / 2 + sweep,
        colors: [color.withValues(alpha: 0.6), color],
        transform: const GradientRotation(-pi / 2),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -pi / 2, sweep, false, progress);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.percent != percent || oldDelegate.color != color;
  }
}
