import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/surface_card.dart';

/// Contenido temporal de una sección mientras no tiene pantalla propia.
/// Se reemplaza pantalla por pantalla en las siguientes ramas
/// (feature/tv-screen-inicio, feature/tv-screen-monitoreo, etc.).
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.kicker,
    required this.title,
  });

  final String kicker;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScreenHeader(kicker: kicker, title: title),
          const SizedBox(height: 24),
          Expanded(
            child: SurfaceCard(
              child: Center(
                child: Text(
                  'Pantalla en construcción',
                  style: TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
