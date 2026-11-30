enum TransactionCategory { all, health, travel, food }

class Transaction {
  final String title;
  final String date;
  final double amount;
  final TransactionCategory category;

  const Transaction({
    required this.title,
    required this.date,
    required this.amount,
    required this.category,
  });
}
