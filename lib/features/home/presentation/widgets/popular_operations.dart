import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import 'neumorphic_container.dart';

class PopularOperations extends StatelessWidget {
  const PopularOperations({super.key});

  @override
  Widget build(BuildContext context) {
    const items = <(IconData, String)>[
      (LucideIcons.house, 'All'),
      (LucideIcons.heart, 'Health'),
      (LucideIcons.flag, 'Travel'),
      (LucideIcons.coffee, 'Food'),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final (icon, label) in items)
          Column(
            children: [
              NeumorphicContainer(
                width: 62,
                height: 62,
                radius: 20,
                child: Icon(icon, size: 20, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
