import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/firestore_card_request_data_source.dart';
import '../../data/datasources/firestore_product_data_source.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

final cardRequestDataSourceProvider = Provider((ref) {
  final userId = ref.watch(authProvider).user?.uid ?? '';
  return FirestoreCardRequestDataSource(FirebaseFirestore.instance, userId);
});

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepositoryImpl(
    FirestoreProductDataSource(FirebaseFirestore.instance),
  ),
);

final userProductsProvider = FutureProvider.autoDispose<List<ProductEntity>>((
  ref,
) async {
  final auth = ref.watch(authProvider);
  if (auth.user == null) return [];
  final repo = ref.watch(productRepositoryProvider);
  return repo.getUserProducts(auth.user!.uid);
});

final productProvider = FutureProvider.autoDispose
    .family<ProductEntity?, String>((ref, productId) async {
      final auth = ref.watch(authProvider);
      if (auth.user == null) return null;
      final repo = ref.watch(productRepositoryProvider);
      return repo.getProduct(auth.user!.uid, productId);
    });
