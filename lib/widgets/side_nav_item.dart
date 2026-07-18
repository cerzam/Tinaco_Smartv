import 'package:flutter/material.dart';
import '../models/nav_section.dart';
import '../theme/app_colors.dart';

/// Un ítem del sidebar. `selected` dibuja el anillo de foco tipo D-pad
/// (borde azul con glow) que se ve en el mockup sobre la sección activa.
class SideNavItem extends StatelessWidget {
  const SideNavItem({
    super.key,
    required this.section,
    required this.selected,
    this.onTap,
  });

  final NavSection section;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: selected ? AppColors.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? AppColors.focusRing : Colors.transparent,
                width: 2,
              ),
              boxShadow: selected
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
                  section.icon,
                  size: 20,
                  color: selected ? AppColors.textPrimary : AppColors.textTertiary,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    section.label,
                    style: TextStyle(
                      color: selected ? AppColors.textPrimary : AppColors.textTertiary,
                      fontSize: 15,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  section.order,
                  style: TextStyle(
                    color: selected ? AppColors.textTertiary : AppColors.textFaint,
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
