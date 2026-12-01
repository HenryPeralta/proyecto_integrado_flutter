import '../../domain/entities/bank_card.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_data_source.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeDataSource dataSource;
  const HomeRepositoryImpl(this.dataSource);

  @override
  Future<BankCard> getMainCard() => dataSource.getMainCard();
}
