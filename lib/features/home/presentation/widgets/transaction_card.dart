import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/transaction.dart';
import 'neumorphic_container.dart';
import 'transaction_detail_modal.dart';

class TransactionCard extends StatelessWidget {
  final Transaction transaction;

  const TransactionCard({super.key, required this.transaction});

  IconData _getIcon(TransactionCategory category) {
    return switch (category) {
      TransactionCategory.health => LucideIcons.heart,
      TransactionCategory.travel => LucideIcons.flag,
      TransactionCategory.food => LucideIcons.coffee,
      TransactionCategory.services => LucideIcons.receipt,
      TransactionCategory.all => LucideIcons.wallet,
    };
  }

  Color _getCategoryColor(TransactionCategory category, TransactionType type) {
    if (type == TransactionType.income) {
      return const Color(0xFF4CAF50); // Verde
    }
    return switch (category) {
      TransactionCategory.health => const Color(0xFFE74C3C),
      TransactionCategory.travel => const Color(0xFF3498DB),
      TransactionCategory.food => const Color(0xFFF39C12),
      TransactionCategory.services => AppColors.orange,
      TransactionCategory.all => AppColors.orange,
    };
  }

  @override
  Widget build(BuildContext context) {
    final amount = transaction.amount.abs();
    final sign = transaction.type == TransactionType.expense ? '-' : '+';
    final amountColor = transaction.type == TransactionType.expense
        ? const Color(0xFFE74C3C)
        : const Color(0xFF4CAF50);

    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          builder: (_) => TransactionDetailModal(transaction: transaction),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
            BoxShadow(
              color: Colors.white70,
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Ícono circular neumórfico
            NeumorphicContainer(
              width: 50,
              height: 50,
              circle: true,
              shadows: AppShadows.soft,
              child: Icon(
                _getIcon(transaction.category),
                size: 20,
                color: _getCategoryColor(
                  transaction.category,
                  transaction.type,
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Información
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    transaction.date,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            // Monto
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$sign ${amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: amountColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  transaction.time,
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
    );
  }
}
