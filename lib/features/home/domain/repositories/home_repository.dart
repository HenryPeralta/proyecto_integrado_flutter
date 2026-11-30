import '../entities/bank_card.dart';
import '../entities/transaction.dart';

abstract class HomeRepository {
  Future<BankCard> getMainCard();
  Future<List<Transaction>> getTransactions();
}
