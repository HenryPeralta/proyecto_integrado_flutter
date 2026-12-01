import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/transaction.dart';

class FilterPills extends StatefulWidget {
  final Function(TransactionType?) onFilterChanged;

  const FilterPills({super.key, required this.onFilterChanged});

  @override
  State<FilterPills> createState() => _FilterPillsState();
}

class _FilterPillsState extends State<FilterPills> {
  TransactionType? _selectedFilter;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterPill(
            label: 'All',
            isSelected: _selectedFilter == null,
            onTap: () {
              setState(() => _selectedFilter = null);
              widget.onFilterChanged(null);
            },
          ),
          const SizedBox(width: 10),
          _FilterPill(
            label: 'Income',
            isSelected: _selectedFilter == TransactionType.income,
            onTap: () {
              setState(() => _selectedFilter = TransactionType.income);
              widget.onFilterChanged(TransactionType.income);
            },
          ),
          const SizedBox(width: 10),
          _FilterPill(
            label: 'Expenses',
            isSelected: _selectedFilter == TransactionType.expense,
            onTap: () {
              setState(() => _selectedFilter = TransactionType.expense);
              widget.onFilterChanged(TransactionType.expense);
            },
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: isSelected
              ? const LinearGradient(
                  colors: [AppColors.orange, AppColors.amber],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: !isSelected ? AppColors.background : null,
          boxShadow: [
            if (!isSelected) ...[
              const BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
              const BoxShadow(
                color: Colors.white70,
                blurRadius: 6,
                offset: Offset(0, -2),
              ),
            ] else
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
