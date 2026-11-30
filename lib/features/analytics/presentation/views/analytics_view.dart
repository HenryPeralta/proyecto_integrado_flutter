import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/widgets/neumorphic_container.dart';
import '../../domain/entities/period_stats.dart';
import '../widgets/category_breakdown.dart';
import '../widgets/comparison_chart.dart';
import '../widgets/summary_cards.dart';

class AnalyticsView extends StatefulWidget {
  const AnalyticsView({super.key});

  @override
  State<AnalyticsView> createState() => _AnalyticsViewState();
}

class _AnalyticsViewState extends State<AnalyticsView> {
  static const _cards = ['Card **** 3456', 'Card **** 8821'];

  StatsPeriod _period = StatsPeriod.month;
  String _card = _cards.first;

  @override
  Widget build(BuildContext context) {
    final stats = PeriodStats.of(_period);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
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
              Center(child: _cardSelector()),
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
        ),
      ),
    );
  }

  Widget _cardSelector() {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppShadows.soft,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _card,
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
          style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
          items: [
            for (final c in _cards) DropdownMenuItem(value: c, child: Text(c)),
          ],
          onChanged: (v) => setState(() => _card = v ?? _card),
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
