import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/firestore_transfer_data_source.dart';
import '../../data/datasources/firebase_transfer_helper.dart';
import '../../data/models/transfer_model.dart';

final firebaseAuthProvider = Provider((ref) => FirebaseAuth.instance);
final firebaseFirestoreProvider = Provider((ref) => FirebaseFirestore.instance);

final firestoreTransferDataSourceProvider = Provider(
  (ref) => FirestoreTransferDataSource(
    ref.watch(firebaseFirestoreProvider),
    ref.watch(firebaseAuthProvider),
  ),
);

final firebaseTransferHelperProvider = Provider(
  (ref) => FirebaseTransferHelper(
    ref.watch(firebaseFirestoreProvider),
    ref.watch(firebaseAuthProvider),
  ),
);

final createTransferProvider = FutureProvider.family<TransferModel, TransferModel>(
  (ref, transfer) async {
    final dataSource = ref.watch(firestoreTransferDataSourceProvider);
    return await dataSource.createTransfer(transfer);
  },
);
