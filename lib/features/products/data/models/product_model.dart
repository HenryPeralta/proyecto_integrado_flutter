import '../../domain/entities/product_entity.dart';

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.userId,
    required super.type,
    required super.name,
    required super.balance,
    super.accountNumber,
    super.lastFourDigits,
    super.expiryDate,
    super.cardholderName,
    super.cardType,
    super.level,
    required super.createdAt,
    super.status,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      type: _parseProductType(map['type'] as String?),
      name: map['name'] as String? ?? '',
      balance: (map['balance'] as num?)?.toDouble() ?? 0.0,
      accountNumber: map['accountNumber'] as String?,
      lastFourDigits: map['lastFourDigits'] as String?,
      expiryDate: map['expiryDate'] as String?,
      cardholderName: map['cardholderName'] as String?,
      cardType: _parseCardType(map['cardType'] as String?),
      level: _parseCreditCardLevel(map['level'] as String?),
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
      status: map['status'] as String? ?? 'active',
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'userId': userId,
    'type': type.name,
    'name': name,
    'balance': balance,
    'accountNumber': accountNumber,
    'lastFourDigits': lastFourDigits,
    'expiryDate': expiryDate,
    'cardholderName': cardholderName,
    'cardType': cardType?.name,
    'level': level?.name,
    'createdAt': createdAt.toIso8601String(),
    'status': status,
  };

  static ProductType _parseProductType(String? value) {
    return ProductType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ProductType.card,
    );
  }

  static CardType? _parseCardType(String? value) {
    if (value == null) return null;
    return CardType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => CardType.debit,
    );
  }

  static CreditCardLevel? _parseCreditCardLevel(String? value) {
    if (value == null) return null;
    return CreditCardLevel.values.firstWhere(
      (e) => e.name == value,
      orElse: () => CreditCardLevel.standard,
    );
  }
}
