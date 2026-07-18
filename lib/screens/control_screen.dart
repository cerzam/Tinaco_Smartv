import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/rule_card.dart';
import '../widgets/segmented_toggle.dart';
import '../widgets/surface_card.dart';

/// Pantalla "Control": modo de operación de la bomba y reglas de
/// automatización.
///
/// Estado local de ejemplo (modo/bomba). Se conecta a la escritura real
/// en Firebase en feature/tv-firebase-control.
class ControlScreen extends StatefulWidget {
  const ControlScreen({super.key});

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen> {
  bool _modoAuto = true;
  bool _bombaEncendida = false;

  void _toggleBomba() {
    if (_modoAuto) return;
    setState(() => _bombaEncendida = !_bombaEncendida);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 18, 28, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: ScreenHeader(kicker: 'Bomba de agua', title: 'Control'),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Estado actual',
                    style: TextStyle(color: AppColors.textTertiary, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _bombaEncendida ? 'Encendida' : 'Apagada',
                    style: TextStyle(
                      color: _bombaEncendida ? AppColors.accentGreen : AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 5,
                  child: SurfaceCard(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'MODO DE OPERACIÓN',
                          style: TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 14),
                        SegmentedToggle(
                          labels: const ['Automático', 'Manual'],
                          selectedIndex: _modoAuto ? 0 : 1,
                          onChanged: (i) => setState(() => _modoAuto = i == 0),
                        ),
                        const SizedBox(height: 24),
                        _PowerButton(
                          key: const Key('power-button'),
                          encendida: _bombaEncendida,
                          enabled: !_modoAuto,
                          onTap: _toggleBomba,
                        ),
                        const SizedBox(height: 14),
                        if (_modoAuto)
                          const Text(
                            'Cambia a modo manual para controlar la bomba directamente',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textFaint, fontSize: 11),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 5,
                  child: SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'REGLAS DE AUTOMATIZACIÓN',
                          style: TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Expanded(
                          child: Column(
                            children: [
                              Expanded(
                                child: RuleCard(
                                  title: 'Encender bomba',
                                  description: 'Cuando el nivel baja de 30%',
                                ),
                              ),
                              SizedBox(height: 8),
                              Expanded(
                                child: RuleCard(
                                  title: 'Apagar bomba',
                                  description: 'Cuando el nivel llega a 95%',
                                ),
                              ),
                              SizedBox(height: 8),
                              Expanded(
                                child: RuleCard(
                                  title: 'Alerta de nivel crítico',
                                  description: 'Notificar si el nivel baja de 15%',
                                ),
                              ),
                              SizedBox(height: 8),
                              Expanded(
                                child: RuleCard(
                                  title: 'Tiempo máximo encendida',
                                  description: 'Apagado forzado tras 20 min',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PowerButton extends StatefulWidget {
  const _PowerButton({
    super.key,
    required this.encendida,
    required this.enabled,
    required this.onTap,
  });

  final bool encendida;
  final bool enabled;
  final VoidCallback onTap;

  @override
  State<_PowerButton> createState() => _PowerButtonState();
}

class _PowerButtonState extends State<_PowerButton> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.encendida ? AppColors.accentGreen : AppColors.textTertiary;

    return Opacity(
      opacity: widget.enabled ? 1 : 0.4,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          canRequestFocus: widget.enabled,
          onFocusChange: (hasFocus) => setState(() => _hasFocus = hasFocus),
          onTap: widget.enabled ? widget.onTap : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 160,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _hasFocus ? AppColors.focusRing : AppColors.borderMedium,
                width: _hasFocus ? 2 : 1,
              ),
              boxShadow: _hasFocus
                  ? [
                      BoxShadow(
                        color: AppColors.focusRing.withValues(alpha: 0.35),
                        blurRadius: 14,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.power_settings_new_rounded, size: 30, color: color),
                const SizedBox(height: 8),
                Text(
                  widget.encendida ? 'Apagar bomba' : 'Encender bomba',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
