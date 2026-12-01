enum TransactionCategory { all, health, travel, food, services }

enum TransactionType { expense, income }

class Transaction {
  final String id;
  final String title;
  final String date;
  final String time;
  final double amount;
  final TransactionCategory category;
  final TransactionType type;
  final String? referenceNumber;
  final String? accountId;
  final String? accountNumber;
  final String? cardId;
  final String? cardUsed;
  final String? description;
  final DateTime? createdAt;

  const Transaction({
    required this.id,
    required this.title,
    required this.date,
    required this.time,
    required this.amount,
    required this.category,
    required this.type,
    this.referenceNumber,
    this.accountId,
    this.accountNumber,
    this.cardId,
    this.cardUsed,
    this.description,
    this.createdAt,
  });
}
