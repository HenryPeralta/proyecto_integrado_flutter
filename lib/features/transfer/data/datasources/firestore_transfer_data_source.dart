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
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Debes iniciar sesión para guardar una transferencia.');
    }

    final accountId = transfer.accountId;
    if (accountId == null || accountId.isEmpty) {
      throw StateError('Selecciona una cuenta para realizar la operación.');
    }

    final type = transfer.type.toLowerCase();
    if (type != 'expense' && type != 'income') {
      throw StateError('El tipo de transacción no es válido.');
    }

    if (!transfer.amount.isFinite) {
      throw StateError('El monto no es válido.');
    }
    final amountInCents = (transfer.amount.abs() * 100).round();
    if (amountInCents <= 0) {
      throw StateError('El monto debe ser mayor que cero.');
    }

    final docRef = _transfersRef.doc();
    final accountRef = _db
        .collection('users')
        .doc(user.uid)
        .collection('products')
        .doc(accountId);

    return _db.runTransaction<TransferModel>((transaction) async {
      final accountSnapshot = await transaction.get(accountRef);
      final accountData = accountSnapshot.data();
      if (!accountSnapshot.exists || accountData == null) {
        throw StateError('La cuenta seleccionada ya no está disponible.');
      }

      final status = (accountData['status'] as String? ?? 'active')
          .toLowerCase();
      if (status != 'active') {
        throw StateError('La cuenta seleccionada no está activa.');
      }

      final accountNumberValue = accountData['accountNumber'];
      if (accountNumberValue is! String || accountNumberValue.trim().isEmpty) {
        throw StateError(
          'La cuenta seleccionada no tiene un número de cuenta configurado.',
        );
      }

      final balanceValue = accountData['balance'];
      if (balanceValue is! num) {
        throw StateError('La cuenta no tiene un saldo válido.');
      }
      final balanceInCents = (balanceValue.toDouble() * 100).round();

      if (type == 'expense' && amountInCents > balanceInCents) {
        throw InsufficientBalanceException(
          available: balanceInCents / 100,
          required: amountInCents / 100,
        );
      }

      final updatedBalanceInCents = type == 'expense'
          ? balanceInCents - amountInCents
          : balanceInCents + amountInCents;
      final transferWithId = TransferModel(
        id: docRef.id,
        userId: user.uid,
        title: transfer.title,
        date: transfer.date,
        time: transfer.time,
        amount: amountInCents / 100,
        category: transfer.category,
        type: type,
        referenceNumber: transfer.referenceNumber,
        accountId: accountId,
        accountNumber: accountNumberValue.trim(),
        description: transfer.description,
        createdAt: transfer.createdAt,
      );

      transaction.update(accountRef, {'balance': updatedBalanceInCents / 100});
      transaction.set(docRef, transferWithId.toMap());

      return transferWithId;
    });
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
    final transferRef = _transfersRef.doc(transferId);
    await _db.runTransaction<void>((transaction) async {
      final transferSnapshot = await transaction.get(transferRef);
      if (!transferSnapshot.exists) return;

      final transferData = transferSnapshot.data();
      if (transferData == null) {
        throw StateError(
          'No se pudo leer el movimiento que se desea eliminar.',
        );
      }

      final accountId =
          transferData['accountId'] as String? ??
          transferData['cardId'] as String?;
      if (accountId != null && accountId.isNotEmpty) {
        final accountRef = _db
            .collection('users')
            .doc(_currentUserId)
            .collection('products')
            .doc(accountId);
        final accountSnapshot = await transaction.get(accountRef);
        final accountData = accountSnapshot.data();
        if (!accountSnapshot.exists || accountData == null) {
          throw StateError('No se encontró la cuenta asociada al movimiento.');
        }

        final balanceValue = accountData['balance'];
        final amountValue = transferData['amount'];
        if (balanceValue is! num || amountValue is! num) {
          throw StateError('El saldo o el monto del movimiento no es válido.');
        }

        final balanceInCents = (balanceValue.toDouble() * 100).round();
        final amountInCents = (amountValue.toDouble().abs() * 100).round();
        final type = transferData['type'] as String? ?? '';
        final updatedBalanceInCents = switch (type) {
          'expense' => balanceInCents + amountInCents,
          'income' => balanceInCents - amountInCents,
          _ => throw StateError('El tipo de movimiento no es válido.'),
        };
        if (updatedBalanceInCents < 0) {
          throw StateError(
            'No se puede eliminar el ingreso porque el saldo ya fue utilizado.',
          );
        }

        transaction.update(accountRef, {
          'balance': updatedBalanceInCents / 100,
        });
      }

      transaction.delete(transferRef);
    });
  }
}

class InsufficientBalanceException implements Exception {
  final double available;
  final double required;

  const InsufficientBalanceException({
    required this.available,
    required this.required,
  });

  @override
  String toString() =>
      'Saldo insuficiente. Disponible: \$${available.toStringAsFixed(2)}; '
      'monto requerido: \$${required.toStringAsFixed(2)}.';
}
