import '../entities/transaction.dart';
import '../repositories/home_repository.dart';

class GetTransactions {
  final HomeRepository repository;
  const GetTransactions(this.repository);

  Future<List<Transaction>> call() => repository.getTransactions();
}
