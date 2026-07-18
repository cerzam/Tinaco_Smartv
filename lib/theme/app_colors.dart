import 'package:flutter/material.dart';

/// Paleta de SmartDrip TV. Basada en el mockup oscuro (fondo navy,
/// tarjetas slate, acentos azul/morado en gradiente).
class AppColors {
  AppColors._();

  static const background = Color(0xFF0A0F1E);
  static const surface = Color(0xFF111827);

  static const borderSubtle = Color(0x14FFFFFF); // white @ 8%
  static const borderMedium = Color(0x1FFFFFFF); // white @ 12%

  static const textPrimary = Colors.white;
  static const textSecondary = Color(0x80FFFFFF); // white @ 50%
  static const textTertiary = Color(0x4DFFFFFF); // white @ 30%
  static const textFaint = Color(0x33FFFFFF); // white @ 20%

  static const accentBlue = Color(0xFF378ADD);
  static const accentPurple = Color(0xFF9B6CF5);
  static const accentGreen = Color(0xFF22C55E);
  static const accentOrange = Color(0xFFF59E0B);
  static const accentRed = Color(0xFFEF4444);

  static const gradientStart = Color(0xFF6C7BF5);
  static const gradientEnd = Color(0xFF9B6CF5);
  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gradientStart, gradientEnd],
  );

  /// Anillo de foco de control remoto (D-pad) sobre el item activo/enfocado.
  static const focusRing = Color(0xFF60A5FA);
}
