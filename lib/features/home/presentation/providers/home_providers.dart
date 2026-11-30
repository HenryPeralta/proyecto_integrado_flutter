import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/home_data_source.dart';
import '../../data/repositories/home_repository_impl.dart';
import '../../domain/entities/bank_card.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/home_repository.dart';
import '../../domain/usecases/get_main_card.dart';
import '../../domain/usecases/get_transactions.dart';

final homeDataSourceProvider = Provider<HomeDataSource>(
  (ref) => LocalHomeDataSource(),
);

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => HomeRepositoryImpl(ref.watch(homeDataSourceProvider)),
);

final getMainCardProvider = Provider(
  (ref) => GetMainCard(ref.watch(homeRepositoryProvider)),
);

final getTransactionsProvider = Provider(
  (ref) => GetTransactions(ref.watch(homeRepositoryProvider)),
);

final mainCardProvider = FutureProvider<BankCard>(
  (ref) => ref.watch(getMainCardProvider)(),
);

final transactionsProvider = FutureProvider<List<Transaction>>(
  (ref) => ref.watch(getTransactionsProvider)(),
);
