import '../entities/bank_card.dart';
import '../repositories/home_repository.dart';

class GetMainCard {
  final HomeRepository repository;
  const GetMainCard(this.repository);

  Future<BankCard> call() => repository.getMainCard();
}
