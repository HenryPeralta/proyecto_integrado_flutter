import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/widgets/neumorphic_container.dart';

enum ServiceCategory {
  electricity('Electricity', LucideIcons.zap, 85.50, [
    'Electric Company',
    'PowerGrid',
  ]),
  water('Water', LucideIcons.droplet, 32.20, ['City Water', 'AquaServ']),
  internet('Internet', LucideIcons.wifi, 59.99, ['FiberNet', 'SpeedLink']),
  mobile('Mobile', LucideIcons.smartphone, 20.00, ['TeleMobile', 'CellOne']);

  final String label;
  final IconData icon;
  final double pendingBalance;
  final List<String> providers;

  const ServiceCategory(
    this.label,
    this.icon,
    this.pendingBalance,
    this.providers,
  );
}

class ServiceCategories extends StatelessWidget {
  final ServiceCategory selected;
  final ValueChanged<ServiceCategory> onSelected;
  const ServiceCategories({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final c in ServiceCategory.values)
          GestureDetector(
            onTap: () => onSelected(c),
            child: Column(
              children: [
                NeumorphicContainer(
                  width: 62,
                  height: 62,
                  radius: 20,
                  shadows: c == selected ? AppShadows.soft : AppShadows.raised,
                  child: Icon(
                    c.icon,
                    size: 20,
                    color: c == selected
                        ? AppColors.orange
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  c.label,
                  style: TextStyle(
                    fontSize: 11,
                    color: c == selected
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
