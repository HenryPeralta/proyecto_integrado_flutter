import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto_final_flutter/features/movements/data/models/movement_model.dart';
import 'package:proyecto_final_flutter/features/products/data/models/product_model.dart';
import 'package:proyecto_final_flutter/features/products/domain/entities/product_entity.dart';
import 'package:proyecto_final_flutter/features/transfer/data/models/transfer_model.dart';

void main() {
  const accountNumber = '001234567890';

  test('product model preserves the account number from Firestore', () {
    final product = ProductModel(
      id: 'product-1',
      userId: 'user-1',
      type: ProductType.card,
      name: 'Cuenta principal',
      balance: 500,
      accountNumber: accountNumber,
      createdAt: DateTime(2026, 11, 30),
    );

    final restored = ProductModel.fromMap(product.toMap());

    expect(restored.accountNumber, accountNumber);
  });

  test('new transfers serialize account fields without card fields', () {
    final transfer = _transfer();

    final map = transfer.toMap();
    final restored = TransferModel.fromMap(map);

    expect(map['accountId'], 'product-1');
    expect(map['accountNumber'], accountNumber);
    expect(map.containsKey('cardId'), isFalse);
    expect(map.containsKey('cardUsed'), isFalse);
    expect(restored.accountId, 'product-1');
    expect(restored.accountNumber, accountNumber);
  });

  test('movement model exposes account fields to the domain transaction', () {
    final movement = MovementModel(
      id: 'movement-1',
      userId: 'user-1',
      title: 'Transfer',
      date: '2026-11-30',
      time: '12:00',
      amount: 25,
      category: 'all',
      type: 'expense',
      accountId: 'product-1',
      accountNumber: accountNumber,
      createdAt: DateTime(2026, 11, 30, 12),
    );

    final entity = MovementModel.fromMap(movement.toMap()).toEntity();

    expect(entity.accountId, 'product-1');
    expect(entity.accountNumber, accountNumber);
  });
}

TransferModel _transfer() {
  return TransferModel(
    id: 'movement-1',
    userId: 'user-1',
    title: 'Transfer',
    date: '2026-11-30',
    time: '12:00',
    amount: 25,
    category: 'all',
    type: 'expense',
    accountId: 'product-1',
    accountNumber: '001234567890',
    createdAt: DateTime(2026, 11, 30, 12),
  );
}
