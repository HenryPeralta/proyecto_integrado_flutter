import '../../domain/entities/bank_card.dart';
import '../../domain/entities/transaction.dart';

abstract class HomeDataSource {
  Future<BankCard> getMainCard();
  Future<List<Transaction>> getTransactions();
}

class LocalHomeDataSource implements HomeDataSource {
  @override
  Future<BankCard> getMainCard() async => const BankCard(
    balance: 2676,
    expiry: '09/25',
    number: '2402 3649 7658 3456',
  );

  @override
  Future<List<Transaction>> getTransactions() async => const [
    Transaction(
      title: 'Medical center',
      date: '07.01.2020',
      amount: -600,
      category: TransactionCategory.health,
    ),
    Transaction(
      title: 'Medical center',
      date: '02.01.2020',
      amount: -450,
      category: TransactionCategory.health,
    ),
  ];
}
