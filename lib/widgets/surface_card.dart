import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Tarjeta base reutilizable en todas las pantallas: fondo slate,
/// borde sutil y esquinas redondeadas, igual al mockup.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor ?? AppColors.borderSubtle),
      ),
      child: child,
    );
  }
}

/// Encabezado de sección: kicker en mayúsculas + título grande.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.kicker, required this.title});

  final String kicker;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(kicker.toUpperCase(), style: theme.labelLarge),
        const SizedBox(height: 6),
        Text(title, style: theme.headlineMedium),
      ],
    );
  }
}
