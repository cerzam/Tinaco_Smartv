import 'package:flutter/material.dart';

/// Una sección del sidebar (Inicio, Monitoreo, Control, Historial, Configuración).
class NavSection {
  const NavSection({
    required this.label,
    required this.icon,
    required this.order,
  });

  final String label;
  final IconData icon;

  /// Número mostrado a la derecha del item ("01", "02", ...).
  final String order;
}

const List<NavSection> navSections = [
  NavSection(label: 'Inicio', icon: Icons.home_rounded, order: '01'),
  NavSection(label: 'Monitoreo', icon: Icons.access_time_rounded, order: '02'),
  NavSection(label: 'Control', icon: Icons.power_settings_new_rounded, order: '03'),
  NavSection(label: 'Historial', icon: Icons.bar_chart_rounded, order: '04'),
  NavSection(label: 'Configuración', icon: Icons.settings_rounded, order: '05'),
];
