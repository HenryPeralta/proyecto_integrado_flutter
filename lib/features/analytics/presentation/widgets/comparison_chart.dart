import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/widgets/neumorphic_container.dart';
import '../../domain/entities/period_stats.dart';

class ComparisonChart extends StatelessWidget {
  final PeriodStats stats;

  const ComparisonChart({super.key, required this.stats});

  static const _chartHeight = 150.0;
  static const _incomeColor = Color(0xFFB9ADA3);

  @override
  Widget build(BuildContext context) {
    final maxValue = [
      ...stats.income,
      ...stats.expenses,
    ].reduce((a, b) => a > b ? a : b);
    final barWidth = stats.labels.length > 8 ? 7.0 : 12.0;

    return NeumorphicContainer(
      radius: 28,
      shrink: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Income vs Expenses',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                _legend(_incomeColor, 'Income'),
                const SizedBox(width: 12),
                _legend(AppColors.orange, 'Expenses'),
              ],
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: _chartHeight + 24,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < stats.labels.length; i++)
                    Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _bar(
                              stats.income[i] / maxValue,
                              barWidth,
                              const BoxDecoration(color: _incomeColor),
                            ),
                            const SizedBox(width: 3),
                            _bar(
                              stats.expenses[i] / maxValue,
                              barWidth,
                              const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [AppColors.amber, AppColors.orange],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          stats.labels[i],
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(double fraction, double width, BoxDecoration decoration) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(width / 2),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: width,
        height: (_chartHeight * fraction).clamp(4.0, _chartHeight),
        decoration: decoration,
      ),
    );
  }

  Widget _legend(Color color, String text) => Row(
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 4),
      Text(
        text,
        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
      ),
    ],
  );
}
