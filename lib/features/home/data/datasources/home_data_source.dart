import '../../domain/entities/bank_card.dart';

abstract class HomeDataSource {
  Future<BankCard> getMainCard();
}

class LocalHomeDataSource implements HomeDataSource {
  LocalHomeDataSource();

  @override
  Future<BankCard> getMainCard() async => const BankCard(
    balance: 2676,
    expiry: '09/25',
    number: '2402 3649 7658 3456',
    cardholderName: 'Henry Peralta',
  );
}
