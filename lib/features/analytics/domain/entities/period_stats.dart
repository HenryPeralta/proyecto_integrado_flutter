import '../../../home/domain/entities/transaction.dart';

enum StatsPeriod {
  week('Week'),
  month('Month'),
  year('Year');

  final String label;
  const StatsPeriod(this.label);
}

class PeriodStats {
  final List<String> labels;
  final List<double> income;
  final List<double> expenses;
  final Map<String, double> categories;

  const PeriodStats({
    required this.labels,
    required this.income,
    required this.expenses,
    required this.categories,
  });

  double get totalIncome => income.fold(0, (a, b) => a + b);
  double get totalExpenses => expenses.fold(0, (a, b) => a + b);

  factory PeriodStats.fromTransactions({
    required Iterable<Transaction> transactions,
    required StatsPeriod period,
    DateTime? now,
  }) {
    final referenceDate = now ?? DateTime.now();
    late final DateTime start;
    late final List<String> labels;

    switch (period) {
      case StatsPeriod.week:
        final today = DateTime(
          referenceDate.year,
          referenceDate.month,
          referenceDate.day,
        );
        start = today.subtract(Duration(days: today.weekday - 1));
        labels = const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      case StatsPeriod.month:
        start = DateTime(referenceDate.year, referenceDate.month);
        final daysInMonth = DateTime(
          referenceDate.year,
          referenceDate.month + 1,
          0,
        ).day;
        labels = List.generate(
          (daysInMonth + 6) ~/ 7,
          (index) => 'W${index + 1}',
        );
      case StatsPeriod.year:
        start = DateTime(referenceDate.year);
        labels = const [
          'J',
          'F',
          'M',
          'A',
          'M',
          'J',
          'J',
          'A',
          'S',
          'O',
          'N',
          'D',
        ];
    }

    final end = switch (period) {
      StatsPeriod.week => start.add(const Duration(days: 7)),
      StatsPeriod.month => DateTime(
        referenceDate.year,
        referenceDate.month + 1,
      ),
      StatsPeriod.year => DateTime(referenceDate.year + 1),
    };
    final income = List<double>.filled(labels.length, 0);
    final expenses = List<double>.filled(labels.length, 0);
    final categories = <String, double>{};

    for (final transaction in transactions) {
      final createdAt = transaction.createdAt?.toLocal();
      if (createdAt == null ||
          createdAt.isBefore(start) ||
          !createdAt.isBefore(end)) {
        continue;
      }

      final bucket = switch (period) {
        StatsPeriod.week => DateTime(
          createdAt.year,
          createdAt.month,
          createdAt.day,
        ).difference(start).inDays,
        StatsPeriod.month => (createdAt.day - 1) ~/ 7,
        StatsPeriod.year => createdAt.month - 1,
      };
      final amount = transaction.amount.abs();

      if (transaction.type == TransactionType.income) {
        income[bucket] += amount;
      } else {
        expenses[bucket] += amount;
        if (amount > 0) {
          final category = _categoryLabel(transaction);
          categories.update(
            category,
            (total) => total + amount,
            ifAbsent: () => amount,
          );
        }
      }
    }

    return PeriodStats(
      labels: labels,
      income: income,
      expenses: expenses,
      categories: categories,
    );
  }

  static String _categoryLabel(Transaction transaction) {
    if (transaction.category == TransactionCategory.services ||
        (transaction.description?.toLowerCase().contains('pago simulado a ') ??
            false)) {
      return 'Services';
    }

    return switch (transaction.category) {
      TransactionCategory.food => 'Food',
      TransactionCategory.health => 'Health',
      TransactionCategory.travel => 'Travel',
      TransactionCategory.services => 'Services',
      TransactionCategory.all => 'Other',
    };
  }
}

String formatMoney(double v) {
  final parts = v.toStringAsFixed(2).split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return '\$ $whole.${parts[1]}';
}
