import 'package:flutter/material.dart';
import '../models/nav_section.dart';
import '../theme/app_colors.dart';

/// Un ítem del sidebar.
///
/// - `focusRing` (borde azul con glow) se muestra mientras el ítem tiene
///   el foco real del control remoto (D-pad), sin importar cuál sección
///   esté activa.
/// - `active` marca la sección actualmente visible en el contenido
///   (texto/ícono en blanco y negrita).
class SideNavItem extends StatefulWidget {
  const SideNavItem({
    super.key,
    required this.section,
    required this.active,
    required this.autofocus,
    this.onTap,
  });

  final NavSection section;
  final bool active;
  final bool autofocus;
  final VoidCallback? onTap;

  @override
  State<SideNavItem> createState() => _SideNavItemState();
}

class _SideNavItemState extends State<SideNavItem> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    final highlighted = _hasFocus || widget.active;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          autofocus: widget.autofocus,
          onFocusChange: (hasFocus) => setState(() => _hasFocus = hasFocus),
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: highlighted ? AppColors.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _hasFocus ? AppColors.focusRing : Colors.transparent,
                width: 2,
              ),
              boxShadow: _hasFocus
                  ? [
                      BoxShadow(
                        color: AppColors.focusRing.withValues(alpha: 0.35),
                        blurRadius: 16,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  widget.section.icon,
                  size: 20,
                  color: highlighted ? AppColors.textPrimary : AppColors.textTertiary,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    widget.section.label,
                    style: TextStyle(
                      color: highlighted ? AppColors.textPrimary : AppColors.textTertiary,
                      fontSize: 15,
                      fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  widget.section.order,
                  style: TextStyle(
                    color: highlighted ? AppColors.textTertiary : AppColors.textFaint,
                    fontSize: 11,
                    fontFamily: 'monospace',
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
