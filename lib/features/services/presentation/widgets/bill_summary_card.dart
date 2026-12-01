import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/domain/entities/bank_card.dart';
import '../../../home/presentation/widgets/account_widget.dart';
import '../../../home/presentation/widgets/neumorphic_container.dart';
import '../../../products/domain/entities/product_entity.dart';

class BillSummaryCard extends StatelessWidget {
  final String service;
  final double amount;
  final List<ProductEntity> accounts;
  final ProductEntity? selectedAccount;
  final ValueChanged<String?> onAccountChanged;

  const BillSummaryCard({
    super.key,
    required this.service,
    required this.amount,
    required this.accounts,
    required this.selectedAccount,
    required this.onAccountChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NeumorphicContainer(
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
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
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
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Cuenta para el pago',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        if (selectedAccount != null) ...[
          const SizedBox(height: 12),
          AccountWidget(
            account: BankCard(
              balance: selectedAccount!.balance,
              expiry: '',
              number: '',
              cardholderName: selectedAccount!.cardholderName ?? '',
              accountNumber: selectedAccount!.accountNumber ?? '',
            ),
          ),
        ],
        if (accounts.length > 1) ...[
          const SizedBox(height: 12),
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
                  LucideIcons.wallet,
                  size: 18,
                  color: AppColors.orange,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedAccount?.id,
                      isExpanded: true,
                      hint: const Text(
                        'Seleccionar cuenta',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      items: [
                        for (final account in accounts)
                          DropdownMenuItem(
                            value: account.id,
                            child: Text(
                              account.accountNumber?.isNotEmpty == true
                                  ? 'Cuenta ${account.accountNumber}'
                                  : account.name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                      ],
                      onChanged: onAccountChanged,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
