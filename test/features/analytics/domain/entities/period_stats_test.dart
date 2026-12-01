import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto_final_flutter/features/analytics/domain/entities/period_stats.dart';
import 'package:proyecto_final_flutter/features/home/domain/entities/transaction.dart';

void main() {
  group('PeriodStats.fromTransactions', () {
    test(
      'aggregates the current week and recognizes legacy service payments',
      () {
        final stats = PeriodStats.fromTransactions(
          period: StatsPeriod.week,
          now: DateTime(2026, 6, 17, 12),
          transactions: [
            _transaction(
              id: 'income',
              amount: 200,
              type: TransactionType.income,
              createdAt: DateTime(2026, 6, 15, 9),
            ),
            _transaction(
              id: 'service',
              amount: -35,
              category: TransactionCategory.all,
              description: 'Pago simulado a proveedor de luz',
              createdAt: DateTime(2026, 6, 17, 10),
            ),
            _transaction(
              id: 'outside-week',
              amount: -90,
              createdAt: DateTime(2026, 6, 14, 23),
            ),
          ],
        );

        expect(stats.totalIncome, 200);
        expect(stats.totalExpenses, 35);
        expect(stats.income[0], 200);
        expect(stats.expenses[2], 35);
        expect(stats.categories, {'Services': 35});
      },
    );

    test('keeps empty periods safe for charts and category summaries', () {
      final stats = PeriodStats.fromTransactions(
        period: StatsPeriod.month,
        now: DateTime(2026, 6, 17),
        transactions: const [],
      );

      expect(stats.totalIncome, 0);
      expect(stats.totalExpenses, 0);
      expect(stats.categories, isEmpty);
      expect(stats.income, everyElement(0));
      expect(stats.expenses, everyElement(0));
    });

    test('aggregates transactions into month and year buckets', () {
      final transactions = [
        _transaction(id: 'june', amount: -50, createdAt: DateTime(2026, 6, 30)),
        _transaction(
          id: 'january',
          amount: -25,
          createdAt: DateTime(2026, 1, 5),
        ),
        _transaction(
          id: 'last-year',
          amount: -100,
          createdAt: DateTime(2025, 12, 31),
        ),
      ];

      final monthStats = PeriodStats.fromTransactions(
        period: StatsPeriod.month,
        now: DateTime(2026, 6, 17),
        transactions: transactions,
      );
      final yearStats = PeriodStats.fromTransactions(
        period: StatsPeriod.year,
        now: DateTime(2026, 6, 17),
        transactions: transactions,
      );

      expect(monthStats.totalExpenses, 50);
      expect(monthStats.expenses[4], 50);
      expect(yearStats.totalExpenses, 75);
      expect(yearStats.expenses[0], 25);
      expect(yearStats.expenses[5], 50);
    });
  });
}

Transaction _transaction({
  required String id,
  required double amount,
  DateTime? createdAt,
  TransactionType type = TransactionType.expense,
  TransactionCategory category = TransactionCategory.food,
  String? description,
}) {
  return Transaction(
    id: id,
    title: id,
    date: '',
    time: '',
    amount: amount,
    category: category,
    type: type,
    createdAt: createdAt,
    description: description,
  );
}
