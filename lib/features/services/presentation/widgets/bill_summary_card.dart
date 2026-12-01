import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/widgets/neumorphic_container.dart';
import '../../../products/domain/entities/product_entity.dart';

class BillSummaryCard extends StatelessWidget {
  final String service;
  final double amount;
  final List<ProductEntity> cards;
  final ProductEntity? selectedCard;
  final ValueChanged<String?> onCardChanged;

  const BillSummaryCard({
    super.key,
    required this.service,
    required this.amount,
    required this.cards,
    required this.selectedCard,
    required this.onCardChanged,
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
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedCard?.id,
                        isExpanded: true,
                        hint: const Text(
                          'Select a card',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        items: [
                          for (final card in cards)
                            DropdownMenuItem(
                              value: card.id,
                              child: Text(
                                'Card **** ${card.lastFourDigits ?? '----'}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                        ],
                        onChanged: cards.isEmpty ? null : onCardChanged,
                      ),
                    ),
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
