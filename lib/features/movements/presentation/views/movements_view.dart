import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/domain/entities/transaction.dart';
import '../../../home/presentation/widgets/filter_pills.dart';
import '../../../home/presentation/widgets/neumorphic_container.dart';
import '../../../home/presentation/widgets/neumorphic_search_bar.dart';
import '../../../home/presentation/widgets/transaction_card.dart';
import '../providers/movements_providers.dart';

class MovementsView extends ConsumerStatefulWidget {
  const MovementsView({super.key});

  @override
  ConsumerState<MovementsView> createState() => _MovementsViewState();
}

class _MovementsViewState extends ConsumerState<MovementsView> {
  String _searchQuery = '';
  TransactionType? _selectedFilter;

  @override
  Widget build(BuildContext context) {
    final transactions = ref.watch(transactionsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: transactions.when(
          data: (allTransactions) {
            // Filtrar por tipo de transacción
            final filtered = _selectedFilter == null
                ? allTransactions
                : allTransactions
                      .where((t) => t.type == _selectedFilter)
                      .toList();

            // Filtrar por búsqueda
            final searched = _searchQuery.isEmpty
                ? filtered
                : filtered
                      .where(
                        (t) =>
                            t.title.toLowerCase().contains(
                              _searchQuery.toLowerCase(),
                            ) ||
                            t.date.toLowerCase().contains(
                              _searchQuery.toLowerCase(),
                            ),
                      )
                      .toList();

            // Agrupar por fecha
            final grouped = _groupByDate(searched);

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Encabezado mejorado
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    child: Row(
                      children: [
                        // Botón atrás
                        NeumorphicContainer(
                          width: 46,
                          height: 46,
                          circle: true,
                          shadows: AppShadows.soft,
                          child: IconButton(
                            icon: const Icon(
                              LucideIcons.chevronLeft,
                              color: AppColors.textPrimary,
                              size: 20,
                            ),
                            onPressed: () => Navigator.pop(context),
                            padding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Título
                        const Expanded(
                          child: Text(
                            'All Movements',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        // Botón filtro/calendario
                        NeumorphicContainer(
                          width: 46,
                          height: 46,
                          circle: true,
                          shadows: AppShadows.soft,
                          child: IconButton(
                            icon: const Icon(
                              LucideIcons.calendar,
                              color: AppColors.textPrimary,
                              size: 20,
                            ),
                            onPressed: () {},
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Barra de búsqueda
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: NeumorphicSearchBar(
                      onSearch: (query) {
                        setState(() => _searchQuery = query);
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Filtros rápidos
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: FilterPills(
                      onFilterChanged: (type) {
                        setState(() => _selectedFilter = type);
                      },
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Lista de transacciones agrupadas
                  if (searched.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              LucideIcons.receiptText,
                              size: 64,
                              color: AppColors.textSecondary.withValues(
                                alpha: 0.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No movements found',
                              style: TextStyle(
                                fontSize: 16,
                                color: AppColors.textSecondary.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final entry in grouped.entries) ...[
                            // Encabezado de fecha
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 8,
                                bottom: 12,
                              ),
                              child: Text(
                                entry.key,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            // Transacciones del día
                            for (final transaction in entry.value)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: TransactionCard(
                                  transaction: transaction,
                                ),
                              ),
                            const SizedBox(height: 8),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.orange),
          ),
          error: (error, stack) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  LucideIcons.alertCircle,
                  size: 48,
                  color: AppColors.textSecondary.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  'Error loading movements',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondary.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Map<String, List<Transaction>> _groupByDate(List<Transaction> transactions) {
    final grouped = <String, List<Transaction>>{};

    for (final transaction in transactions) {
      final date = transaction.date;
      if (!grouped.containsKey(date)) {
        grouped[date] = [];
      }
      grouped[date]!.add(transaction);
    }

    return grouped;
  }
}
