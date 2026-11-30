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

  static const _week = PeriodStats(
    labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    income: [120, 90, 150, 100, 140, 110, 90],
    expenses: [40, 65, 30, 80, 45, 60, 40],
    categories: {'Food': 120, 'Health': 70, 'Travel': 90, 'Services': 80},
  );

  static const _month = PeriodStats(
    labels: ['W1', 'W2', 'W3', 'W4'],
    income: [800, 800, 800, 800],
    expenses: [380, 320, 410, 340],
    categories: {'Food': 420, 'Health': 310, 'Travel': 380, 'Services': 340},
  );

  static const _year = PeriodStats(
    labels: ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'],
    income: [
      3200,
      3200,
      3200,
      3200,
      3200,
      3200,
      3200,
      3200,
      3200,
      3200,
      3200,
      3200,
    ],
    expenses: [
      1400,
      1500,
      1450,
      1600,
      1350,
      1500,
      1450,
      1550,
      1400,
      1500,
      1350,
      1350,
    ],
    categories: {
      'Food': 5040,
      'Health': 3720,
      'Travel': 4560,
      'Services': 4080,
    },
  );

  static PeriodStats of(StatsPeriod p) => switch (p) {
    StatsPeriod.week => _week,
    StatsPeriod.month => _month,
    StatsPeriod.year => _year,
  };
}

String formatMoney(double v) {
  final parts = v.toStringAsFixed(2).split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return '\$ $whole.${parts[1]}';
}
