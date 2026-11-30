import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/widgets/neumorphic_container.dart';

class BillSummaryCard extends StatelessWidget {
  final String service;
  final double amount;
  final String cardLastDigits;

  const BillSummaryCard({
    super.key,
    required this.service,
    required this.amount,
    required this.cardLastDigits,
  });

  @override
  Widget build(BuildContext context) {
    return NeumorphicContainer(
      radius: 28,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$service bill',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'Pending Balance',
                  style: TextStyle(fontSize: 14, color: AppColors.textPrimary),
                ),
                Text(
                  '\$ ${amount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(25),
                boxShadow: AppShadows.soft,
              ),
              child: Row(
                children: [
                  const Icon(
                    LucideIcons.creditCard,
                    size: 18,
                    color: AppColors.orange,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Card **** $cardLastDigits',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    LucideIcons.chevronDown,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
