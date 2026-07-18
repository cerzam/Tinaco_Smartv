import 'package:flutter/material.dart';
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
/// En esta rama (feature/tv-design-system) la sección activa queda fija
/// en "Inicio" y el contenido es un placeholder — la navegación real
/// entre secciones y el foco de control remoto llegan en
/// feature/tv-navigation.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          const SideNav(selectedIndex: 0),
          const Expanded(
            child: PlaceholderScreen(
              kicker: 'Panel principal',
              title: 'Inicio',
            ),
          ),
        ],
      ),
    );
  }
}
