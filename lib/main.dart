import 'package:flutter/material.dart';
import 'models/nav_section.dart';
import 'screens/configuracion_screen.dart';
import 'screens/control_screen.dart';
import 'screens/historial_screen.dart';
import 'screens/inicio_screen.dart';
import 'screens/monitoreo_screen.dart';
import 'screens/placeholder_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/side_nav.dart';

void main() {
  runApp(const SmartDripApp());
}

class SmartDripApp extends StatelessWidget {
  const SmartDripApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartDrip TV',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const HomeShell(),
    );
  }
}

/// Shell principal: sidebar fijo + área de contenido.
///
/// Navegación real entre las 5 secciones: tap/Enter en un ítem del
/// sidebar cambia la sección activa. El foco visual (D-pad) se maneja
/// dentro de cada [SideNavItem]; Flutter traduce las teclas de
/// dirección del control remoto de Android TV a foco de teclado, así
/// que arriba/abajo mueven el foco sin código adicional.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  void _goTo(int index) => setState(() => _selectedIndex = index);

  Widget _buildContent() {
    final section = navSections[_selectedIndex];

    if (_selectedIndex == 0) {
      return InicioScreen(key: const ValueKey(0), onNavigate: _goTo);
    }
    if (_selectedIndex == 1) {
      return const MonitoreoScreen(key: ValueKey(1));
    }
    if (_selectedIndex == 2) {
      return const ControlScreen(key: ValueKey(2));
    }
    if (_selectedIndex == 3) {
      return const HistorialScreen(key: ValueKey(3));
    }
    if (_selectedIndex == 4) {
      return const ConfiguracionScreen(key: ValueKey(4));
    }

    return PlaceholderScreen(
      key: ValueKey(_selectedIndex),
      kicker: section.kicker,
      title: section.label,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          SideNav(
            selectedIndex: _selectedIndex,
            onSectionSelected: _goTo,
          ),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }
}
