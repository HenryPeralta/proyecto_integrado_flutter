import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/widgets/neumorphic_container.dart';
import '../../domain/entities/period_stats.dart';

class CategoryBreakdown extends StatelessWidget {
  final Map<String, double> categories;

  const CategoryBreakdown({super.key, required this.categories});

  static const _icons = {
    'Food': LucideIcons.coffee,
    'Health': LucideIcons.heart,
    'Travel': LucideIcons.flag,
    'Services': LucideIcons.receipt,
  };

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const NeumorphicContainer(
        radius: 22,
        shrink: true,
        child: Padding(
          padding: EdgeInsets.all(18),
          child: Center(
            child: Text(
              'No expenses in this period',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ),
      );
    }

    final max = categories.values.reduce((a, b) => a > b ? a : b);
    return Column(
      children: [
        for (final e in categories.entries) ...[
          NeumorphicContainer(
            radius: 22,
            shrink: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(
                    _icons[e.key] ?? LucideIcons.house,
                    size: 20,
                    color: AppColors.textPrimary,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.key,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _ProgressBar(value: e.value / max),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    formatMoney(e.value),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final double value;
  const _ProgressBar({required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 8,
      decoration: BoxDecoration(
        color: const Color(0xFFE6DFD7),
        borderRadius: BorderRadius.circular(4),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: value.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            gradient: const LinearGradient(
              colors: [AppColors.amber, AppColors.orange],
            ),
          ),
        ),
      ),
    );
  }
}
