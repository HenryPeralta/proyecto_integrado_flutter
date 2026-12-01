import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/home_data_source.dart';
import '../../data/repositories/home_repository_impl.dart';
import '../../domain/entities/bank_card.dart';
import '../../domain/repositories/home_repository.dart';
import '../../domain/usecases/get_main_card.dart';
import '../../../products/presentation/providers/product_providers.dart';

final firebaseAuthProvider = Provider((ref) => FirebaseAuth.instance);
final firebaseFirestoreProvider = Provider((ref) => FirebaseFirestore.instance);

final homeDataSourceProvider = Provider<HomeDataSource>(
  (ref) => LocalHomeDataSource(),
);

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => HomeRepositoryImpl(ref.watch(homeDataSourceProvider)),
);

final getMainCardProvider = Provider(
  (ref) => GetMainCard(ref.watch(homeRepositoryProvider)),
);

final mainCardProvider = FutureProvider<BankCard>((ref) async {
  final products = await ref.watch(userProductsProvider.future);
  if (products.isEmpty) {
    return const BankCard(
      balance: 0,
      expiry: '',
      number: '',
      cardholderName: '',
      accountNumber: '',
    );
  }
  final p = products.first;
  return BankCard(
    balance: p.balance,
    expiry: p.expiryDate ?? '00/00',
    number: '•••• •••• •••• ${p.lastFourDigits ?? '0000'}',
    cardholderName: p.cardholderName ?? '',
    accountNumber: p.accountNumber ?? '',
  );
});
