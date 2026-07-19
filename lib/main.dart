import 'dart:async';
import 'package:flutter/material.dart';
import 'models/nav_section.dart';
import 'models/tinaco_data.dart';
import 'screens/configuracion_screen.dart';
import 'screens/control_screen.dart';
import 'screens/historial_screen.dart';
import 'screens/inicio_screen.dart';
import 'screens/monitoreo_screen.dart';
import 'screens/placeholder_screen.dart';
import 'services/tinaco_service.dart';
import 'theme/app_theme.dart';
import 'widgets/side_nav.dart';

void main() {
  runApp(const SmartDripApp());
}

class SmartDripApp extends StatelessWidget {
  const SmartDripApp({super.key, this.tinacoService});

  /// Permite inyectar un servicio de prueba en los widget tests, sin
  /// hacer peticiones de red reales.
  final TinacoService? tinacoService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartDrip TV',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: HomeShell(tinacoService: tinacoService),
    );
  }
}

/// Shell principal: sidebar fijo + área de contenido.
///
/// Se suscribe una sola vez a [TinacoService] y reparte el último
/// [TinacoData] conocido a las pantallas que muestran datos en vivo
/// (Inicio, Monitoreo, Historial), para no abrir una conexión por
/// pantalla.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.tinacoService});

  final TinacoService? tinacoService;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  late final _tinacoService = widget.tinacoService ?? TinacoService();
  StreamSubscription<TinacoData>? _tinacoSub;
  TinacoData? _tinaco;

  @override
  void initState() {
    super.initState();
    _tinacoSub = _tinacoService.watch().listen((data) {
      setState(() => _tinaco = data);
    });
  }

  @override
  void dispose() {
    _tinacoSub?.cancel();
    super.dispose();
  }

  void _goTo(int index) => setState(() => _selectedIndex = index);

  Widget _buildContent() {
    final section = navSections[_selectedIndex];

    if (_selectedIndex == 0) {
      return InicioScreen(key: const ValueKey(0), data: _tinaco, onNavigate: _goTo);
    }
    if (_selectedIndex == 1) {
      return MonitoreoScreen(
        key: const ValueKey(1),
        data: _tinaco,
        onActualizar: _tinacoService.solicitarActualizacion,
      );
    }
    if (_selectedIndex == 2) {
      return ControlScreen(
        key: const ValueKey(2),
        data: _tinaco,
        onSetModo: (auto) => _tinacoService.setModo(automatico: auto),
        onToggleBomba: () {
          final actual = _tinaco?.bombaEncendida ?? false;
          _tinacoService.setBomba(!actual);
        },
      );
    }
    if (_selectedIndex == 3) {
      return HistorialScreen(key: const ValueKey(3), nivelActual: _tinaco?.nivelActual);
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
