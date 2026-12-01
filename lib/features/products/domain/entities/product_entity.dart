enum ProductType { card, credit, insurance }

enum CardType { debit, credit }

enum CreditCardLevel { standard, silver, gold, black, diamond }

class ProductEntity {
  final String id;
  final String userId;
  final ProductType type;
  final String name;
  final double balance;
  final String? accountNumber;
  final String? lastFourDigits;
  final String? expiryDate;
  final String? cardholderName;
  final CardType? cardType;
  final CreditCardLevel? level;
  final DateTime createdAt;
  final String status;

  const ProductEntity({
    required this.id,
    required this.userId,
    required this.type,
    required this.name,
    required this.balance,
    this.accountNumber,
    this.lastFourDigits,
    this.expiryDate,
    this.cardholderName,
    this.cardType,
    this.level,
    required this.createdAt,
    this.status = 'active',
  });
}
