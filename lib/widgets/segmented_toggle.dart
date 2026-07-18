import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Selector de dos opciones (ej. "Automático" / "Manual"). La opción
/// seleccionada se resalta con el gradiente de marca.
class SegmentedToggle extends StatelessWidget {
  const SegmentedToggle({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(labels.length, (i) {
        final selected = i == selectedIndex;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i == labels.length - 1 ? 0 : 10),
            child: _SegmentButton(
              key: ValueKey('segment-${labels[i]}'),
              label: labels[i],
              selected: selected,
              onTap: () => onChanged(i),
            ),
          ),
        );
      }),
    );
  }
}

class _SegmentButton extends StatefulWidget {
  const _SegmentButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_SegmentButton> createState() => _SegmentButtonState();
}

class _SegmentButtonState extends State<_SegmentButton> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onFocusChange: (hasFocus) => setState(() => _hasFocus = hasFocus),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            gradient: widget.selected ? AppColors.brandGradient : null,
            color: widget.selected ? null : AppColors.surface,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: _hasFocus
                  ? AppColors.focusRing
                  : (widget.selected ? Colors.transparent : AppColors.borderMedium),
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
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: widget.selected ? Colors.white : AppColors.textTertiary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
