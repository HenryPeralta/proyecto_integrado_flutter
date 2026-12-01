import '../entities/bank_card.dart';

abstract class HomeRepository {
  Future<BankCard> getMainCard();
}
