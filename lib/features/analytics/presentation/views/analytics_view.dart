import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/domain/entities/transaction.dart';
import '../../../home/presentation/widgets/neumorphic_container.dart';
import '../../../movements/presentation/providers/movements_providers.dart';
import '../../domain/entities/period_stats.dart';
import '../widgets/category_breakdown.dart';
import '../widgets/comparison_chart.dart';
import '../widgets/summary_cards.dart';

class AnalyticsView extends ConsumerStatefulWidget {
  const AnalyticsView({super.key});

  @override
  ConsumerState<AnalyticsView> createState() => _AnalyticsViewState();
}

class _AnalyticsViewState extends ConsumerState<AnalyticsView> {
  static const _allAccounts = 'all';
  StatsPeriod _period = StatsPeriod.month;
  String _account = _allAccounts;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ref
            .watch(analyticsTransactionsProvider)
            .when(
              data: _buildAnalytics,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Unable to load analytics: $error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ),
            ),
      ),
    );
  }

  Widget _buildAnalytics(List<Transaction> transactions) {
    final accountNumbers =
        transactions
            .map((transaction) => transaction.accountNumber?.trim())
            .where((accountNumber) => accountNumber?.isNotEmpty == true)
            .whereType<String>()
            .toSet()
            .toList()
          ..sort();
    final selectedAccount =
        _account == _allAccounts || !accountNumbers.contains(_account)
        ? _allAccounts
        : _account;
    final filteredTransactions = selectedAccount == _allAccounts
        ? transactions
        : transactions
              .where(
                (transaction) =>
                    transaction.accountNumber?.trim() == selectedAccount,
              )
              .toList();
    final stats = PeriodStats.fromTransactions(
      transactions: filteredTransactions,
      period: _period,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).maybePop(),
                child: const NeumorphicContainer(
                  width: 44,
                  height: 44,
                  circle: true,
                  shadows: AppShadows.soft,
                  child: Icon(
                    LucideIcons.arrowLeft,
                    size: 20,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const Expanded(
                child: Center(
                  child: Text(
                    'Analytics',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 44),
            ],
          ),
          const SizedBox(height: 18),
          Center(child: _accountSelector(accountNumbers, selectedAccount)),
          const SizedBox(height: 22),
          _PeriodTabs(
            selected: _period,
            onChanged: (p) => setState(() => _period = p),
          ),
          const SizedBox(height: 22),
          SummaryCards(stats: stats),
          const SizedBox(height: 22),
          ComparisonChart(stats: stats),
          const SizedBox(height: 26),
          const Text(
            'Spending by Category',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          CategoryBreakdown(categories: stats.categories),
        ],
      ),
    );
  }

  Widget _accountSelector(List<String> accounts, String selectedAccount) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppShadows.soft,
      ),
      child: DropdownButtonHideUnderline(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.wallet, size: 16, color: AppColors.orange),
            const SizedBox(width: 8),
            DropdownButton<String>(
              value: selectedAccount,
              icon: const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Icon(
                  LucideIcons.chevronDown,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
              ),
              dropdownColor: AppColors.background,
              borderRadius: BorderRadius.circular(20),
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
              items: [
                const DropdownMenuItem(
                  value: _allAccounts,
                  child: Text('All accounts'),
                ),
                for (final accountNumber in accounts)
                  DropdownMenuItem(
                    value: accountNumber,
                    child: Text(accountNumber),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _account = value);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PeriodTabs extends StatelessWidget {
  final StatsPeriod selected;
  final ValueChanged<StatsPeriod> onChanged;

  const _PeriodTabs({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppShadows.raised,
      ),
      child: Row(
        children: [
          for (final p in StatsPeriod.values)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(p),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: p == selected
                        ? const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [AppColors.amber, AppColors.orange],
                          )
                        : null,
                    boxShadow: p == selected
                        ? [
                            BoxShadow(
                              color: AppColors.orange.withValues(alpha: 0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    p.label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: p == selected
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
