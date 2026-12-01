import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../home/domain/entities/transaction.dart';
import '../../data/datasources/firestore_movement_data_source.dart';

final transactionsProvider = StreamProvider<List<Transaction>>((ref) {
  final user = ref.watch(authProvider).user;
  if (user == null) return Stream.value(const []);

  final dataSource = FirestoreMovementDataSource(
    FirebaseFirestore.instance,
    user.uid,
  );
  return dataSource.watchMovements().map<List<Transaction>>(
    (models) => models.map<Transaction>((m) => m.toEntity()).toList(),
  );
});
