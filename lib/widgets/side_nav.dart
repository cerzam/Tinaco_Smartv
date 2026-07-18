import 'package:flutter/material.dart';
import '../models/nav_section.dart';
import '../theme/app_colors.dart';
import 'app_logo.dart';
import 'connection_badge.dart';
import 'side_nav_item.dart';

/// Sidebar fijo de navegación (ancho fijo tipo TV, ~340dp).
class SideNav extends StatelessWidget {
  const SideNav({
    super.key,
    required this.selectedIndex,
    this.onSectionSelected,
  });

  final int selectedIndex;
  final ValueChanged<int>? onSectionSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 340,
      decoration: const BoxDecoration(
        border: Border(
          right: BorderSide(color: AppColors.borderSubtle, width: 1),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: AppLogo(),
            ),
            const Divider(color: AppColors.borderSubtle, height: 1),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: navSections.length,
                itemBuilder: (context, index) {
                  return SideNavItem(
                    section: navSections[index],
                    active: index == selectedIndex,
                    autofocus: index == selectedIndex,
                    onTap: () => onSectionSelected?.call(index),
                  );
                },
              ),
            ),
            const Divider(color: AppColors.borderSubtle, height: 1),
            const Padding(
              padding: EdgeInsets.all(20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConnectionBadge(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
