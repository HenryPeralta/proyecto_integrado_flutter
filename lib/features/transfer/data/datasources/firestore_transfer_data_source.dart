import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/transfer_model.dart';

class FirestoreTransferDataSource {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  FirestoreTransferDataSource(this._db, this._auth);

  String get _currentUserId => _auth.currentUser?.uid ?? '';

  CollectionReference<Map<String, dynamic>> get _transfersRef =>
      _db.collection('users').doc(_currentUserId).collection('transactions');

  /// Obtener todas las transferencias del usuario
  Future<List<TransferModel>> getTransfers() async {
    try {
      final snapshot = await _transfersRef
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => TransferModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Crear una nueva transferencia
  Future<TransferModel> createTransfer(TransferModel transfer) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw StateError(
          'Debes iniciar sesión para guardar una transferencia.',
        );
      }
      final docRef = _transfersRef.doc();
      final transferWithId = TransferModel(
        id: docRef.id,
        userId: user.uid,
        title: transfer.title,
        date: transfer.date,
        time: transfer.time,
        amount: transfer.amount,
        category: transfer.category,
        type: transfer.type,
        referenceNumber: transfer.referenceNumber,
        cardUsed: transfer.cardUsed,
        description: transfer.description,
        createdAt: transfer.createdAt,
      );

      await docRef.set(transferWithId.toMap());
      return transferWithId;
    } catch (e) {
      rethrow;
    }
  }

  /// Escuchar transferencias en tiempo real
  Stream<List<TransferModel>> watchTransfers() {
    return _transfersRef.orderBy('createdAt', descending: true).snapshots().map(
      (snapshot) {
        final models = snapshot.docs.map((doc) {
          return TransferModel.fromMap(doc.data());
        }).toList();
        return models;
      },
    );
  }

  /// Eliminar una transferencia
  Future<void> deleteTransfer(String transferId) async {
    try {
      await _transfersRef.doc(transferId).delete();
    } catch (e) {
      rethrow;
    }
  }
}
